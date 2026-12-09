[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ServerExe,
    [string]$ModPath = (Join-Path $PSScriptRoot '..\.hemttout\build'),
    [ValidateRange(1024, 65530)][int]$Port = 24970,
    [string]$RunRoot = [IO.Path]::GetTempPath()
)
$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ServerExe).Path
$mod = (Resolve-Path -LiteralPath $ModPath).Path
$probe = Join-Path $mod 'optionals/@dcac_storage_probe'
foreach ($pbo in @((Join-Path $mod 'addons/dcac_campaign.pbo'), (Join-Path $probe 'addons/dcac_storage_probe.pbo'))) {
    if (!(Test-Path -LiteralPath $pbo -PathType Leaf)) { throw "Missing package: $pbo" }
}
$root = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RunRoot)
$run = Join-Path $root ('dcac-storage-' + [guid]::NewGuid().ToString('N'))
$profile = Join-Path $run 'profile'
$config = Join-Path $run 'server.cfg'
New-Item -ItemType Directory -Path $profile -Force | Out-Null
Write-Output "Storage probe directory: $run"
@"
hostname = "DCAC isolated storage probe";
password = "$([guid]::NewGuid().ToString('N'))";
persistent = 1;
class Missions {
    class Front {
        template = "DCAC_Front.Altis";
        difficulty = "Regular";
    };
};
"@ | Set-Content -LiteralPath $config -Encoding ASCII
$serverArgs = @("-config=$config", "-profiles=$profile", '-name=DCACStorageProbe',
    '-ip=127.0.0.1', "-port=$Port", "-mod=$mod", "-serverMod=$probe", '-autoInit')
$arguments = ($serverArgs | ForEach-Object { '"' + $_ + '"' }) -join ' '

function Invoke-StorageStage([string]$Marker, [string[]]$EarlierReports) {
    $server = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe -Parent) `
        -ArgumentList $arguments -WindowStyle Hidden -PassThru
    try {
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while ($timer.Elapsed.TotalSeconds -lt 120) {
            $log = Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File |
                Where-Object FullName -NotIn $EarlierReports | Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($log) {
                $report = Get-Content -LiteralPath $log.FullName -Raw -ErrorAction SilentlyContinue
                if ($report -match '(?im)\[DCAC STORAGE\] FAIL:[^\r\n]*|Error in expression <|Error position: <') {
                    throw "$($Matches[0]) See $($log.FullName)"
                }
                if ($report -match [regex]::Escape($Marker)) {
                    Write-Output "RPT: $($log.FullName)"
                    Select-String -LiteralPath $log.FullName -Pattern '\[DCAC STORAGE\]' | ForEach-Object Line
                    return
                }
            }
            if ($server.HasExited) { throw "Server exited before $Marker. Check $profile" }
            Start-Sleep -Seconds 1
        }
        throw "Timed out waiting for $Marker. Check $profile"
    } finally {
        if (!$server.HasExited) { $server.Kill(); $server.WaitForExit() }
        $server.Dispose()
    }
}

Invoke-StorageStage -Marker '[DCAC STORAGE] STAGED:' -EarlierReports @()
$firstReports = @(Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File | ForEach-Object FullName)
Invoke-StorageStage -Marker '[DCAC STORAGE] PASS: native profile restart' -EarlierReports $firstReports

# Fault injection on the disposable profile only. Keep a byte-for-byte backup
# made while the test server is stopped.
$missionFiles = @(Get-ChildItem -LiteralPath $profile -Recurse -Filter 'DCAC_Front.vars' -File)
if ($missionFiles.Count -ne 1) { throw 'Expected one mission save file' }
$missionSave = $missionFiles[0].FullName
$missionBackup = Join-Path $run 'DCAC_Front.vars.backup'
Copy-Item -LiteralPath $missionSave -Destination $missionBackup
$bytes = [IO.File]::ReadAllBytes($missionBackup)
if ($bytes.Length -lt 1024) { throw 'Mission save is too small to inject truncation' }
$knownReports = @(Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File | ForEach-Object FullName)
try {
    [IO.File]::WriteAllBytes($missionSave, [byte[]]($bytes[0..127]))
    Invoke-StorageStage -Marker '[DCAC STORAGE] DETECTED: mission checkpoint unavailable' -EarlierReports $knownReports
} finally {
    Copy-Item -LiteralPath $missionBackup -Destination $missionSave -Force
}
$knownReports = @(Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File | ForEach-Object FullName)
Invoke-StorageStage -Marker '[DCAC STORAGE] PASS: native profile restart' -EarlierReports $knownReports
Write-Output '[DCAC STORAGE] PASS: truncated mission file detected; offline backup restored'

# File protocol proof. This writer is a PowerShell stand-in for a native extension.
$folder = (New-Item -ItemType Directory -Path (Join-Path $run 'sidecar')).FullName
$checkpoint = Join-Path $folder 'alpha.json'
$candidate = Join-Path $folder 'alpha.tmp'
$backup = Join-Path $folder 'alpha.previous.json'
$ready = Join-Path $folder 'writer.ready'
$fixture = '{"version":1,"generation":2,"slot":"alpha","clock":12}'
[IO.File]::WriteAllText($checkpoint, $fixture)
$encodedFolder = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($folder))
$writer = @"
`$folder = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('$encodedFolder'))
`$path = Join-Path `$folder 'alpha.tmp'
`$stream = [IO.File]::Open(`$path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
`$bytes = [Text.Encoding]::UTF8.GetBytes('{"version":1,"generation":3,"clock":')
`$stream.Write(`$bytes, 0, `$bytes.Length)
`$stream.Flush(`$true)
[IO.File]::WriteAllText((Join-Path `$folder 'writer.ready'), 'partial write flushed')
Start-Sleep -Seconds 120
"@
$encodedWriter = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($writer))
$shell = (Get-Process -Id $PID).Path
$process = Start-Process -FilePath $shell -ArgumentList @('-NoProfile', '-EncodedCommand', $encodedWriter) `
    -WindowStyle Hidden -PassThru
try {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while (!(Test-Path -LiteralPath $ready)) {
        if ($process.HasExited -or $timer.Elapsed.TotalSeconds -ge 20) { throw 'Sidecar writer never staged a partial file' }
        Start-Sleep -Milliseconds 100
    }
} finally {
    if (!$process.HasExited) { $process.Kill(); $process.WaitForExit() }
    $process.Dispose()
}

$invalid = $false
try { $null = Get-Content -LiteralPath $candidate -Raw | ConvertFrom-Json -ErrorAction Stop } catch { $invalid = $true }
if (!$invalid -or [IO.File]::ReadAllText($checkpoint) -cne $fixture) { throw 'Sidecar interruption recovery failed' }
$next = '{"version":1,"generation":3,"slot":"alpha","clock":30}'
[IO.File]::WriteAllText($candidate, $next)
[IO.File]::Replace($candidate, $checkpoint, $backup)
if ([IO.File]::ReadAllText($checkpoint) -cne $next -or [IO.File]::ReadAllText($backup) -cne $fixture) {
    throw 'Sidecar promotion or prior-generation backup failed'
}
Write-Output '[DCAC STORAGE] PASS: sidecar writer killed mid-write; generation 2 recovered; promotion retained generation 2 backup'
