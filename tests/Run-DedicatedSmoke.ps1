[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ServerExe,
    [string]$ModPath = (Join-Path $PSScriptRoot '@dcac'),
    [ValidateRange(1024, 65530)][int]$Port = 24820,
    [ValidateRange(60, 900)][int]$TimeoutSeconds = 240,
    [ValidateRange(0, 2)][int]$TheaterPreset = 0,
    [string]$RunRoot = [IO.Path]::GetTempPath(),
    [switch]$DistrictPlanner
)
$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ServerExe).Path
$mod = (Resolve-Path -LiteralPath $ModPath).Path
$testMod = Join-Path $mod 'optionals/@dcac_dedicated_test'
foreach ($pbo in @((Join-Path $mod 'addons/dcac_campaign.pbo'), (Join-Path $testMod 'addons/dcac_dedicated_test.pbo'))) {
    if (!(Test-Path -LiteralPath $pbo -PathType Leaf)) { throw "Missing test package file: $pbo" }
}
$run = Join-Path $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RunRoot) ('dcac-smoke-' + [guid]::NewGuid().ToString('N'))
$profile = Join-Path $run 'profile'
$config = Join-Path $run 'server.cfg'
New-Item -ItemType Directory -Path $profile -Force | Out-Null
@"
hostname = "DCAC isolated smoke test";
password = "$([guid]::NewGuid().ToString('N'))";
persistent = 1;
class Missions {
    class Front {
        template = "DCAC_Front.Altis";
        difficulty = "Regular";
        class Params { DCAC_TheaterPreset = $TheaterPreset; DCAC_DistrictPlanner = $([int]$DistrictPlanner.IsPresent); };
    };
};
"@ | Set-Content -LiteralPath $config -Encoding ASCII
# Quote each complete argument for Windows PowerShell's Start-Process.
$serverArgs = @("-config=$config", "-profiles=$profile", '-name=DCACSmoke',
    '-ip=127.0.0.1', "-port=$Port", "-mod=$mod", "-serverMod=$testMod", '-autoInit')
$arguments = ($serverArgs | ForEach-Object { '"' + $_ + '"' }) -join ' '
Write-Host "Smoke-test RPT directory: $profile"
$process = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe -Parent) -ArgumentList $arguments -WindowStyle Hidden -PassThru
try {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
        $log = Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($log) {
            $report = Get-Content -LiteralPath $log.FullName -Raw -ErrorAction SilentlyContinue
            if ($report -match '(?im)\[DCAC TEST\] FAIL:[^\r\n]*|Error in expression <|Error position: <') {
                throw "Arma reported an error: $($Matches[0]). See $($log.FullName)"
            }
            if ($report -match '\[DCAC TEST\] PASS: dedicated Altis startup, campaign suite and empty-server stasis') {
                if ($DistrictPlanner -and $report -notmatch '\[DCAC TEST\] PASS: live district mandates') {
                    throw "Missing district planner evidence. See $($log.FullName)"
                }
                if ($TheaterPreset -and $report -notmatch "\[DCAC TEST\] PASS: live theater preset $TheaterPreset") {
                    throw "Expected live theater preset $TheaterPreset. See $($log.FullName)"
                }
                Write-Output "PASS. Engine RPT: $($log.FullName)"
                return
            }
        }
        if ($process.HasExited) { throw "Server exited before a result. Check $profile" }
        Start-Sleep -Seconds 1
    }
    throw "No completed engine test within $TimeoutSeconds seconds. Check $profile"
} finally {
    if (!$process.HasExited) { $process.Kill(); $process.WaitForExit() }
    $process.Dispose()
}
