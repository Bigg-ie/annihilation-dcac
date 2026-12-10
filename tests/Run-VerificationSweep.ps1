[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ServerExe,
    [Parameter(Mandatory = $true)][string]$ModPath,
    [Parameter(Mandatory = $true)][string]$RunRoot,
    [ValidateRange(1024, 65530)][int]$Port = 24820,
    [ValidateRange(60, 900)][int]$TimeoutSeconds = 240,
    [string[]]$PriorRpt = @()
)

$ErrorActionPreference = 'Stop'
$mod = (Resolve-Path -LiteralPath $ModPath).Path
$server = (Resolve-Path -LiteralPath $ServerExe).Path
$files = foreach ($relative in @('addons/dcac_campaign.pbo', 'optionals/@dcac_dedicated_test/addons/dcac_dedicated_test.pbo', 'optionals/@dcac_storage_probe/addons/dcac_storage_probe.pbo', 'optionals/@dcac_terrain_survey/addons/dcac_terrain_survey.pbo')) {
    $pbo = Get-Item -LiteralPath (Join-Path $mod $relative)
    $signatures = @(Get-ChildItem -LiteralPath $pbo.DirectoryName -Filter ($pbo.Name + '.*.bisign') -File)
    if ($signatures.Count -ne 1) { throw "Expected one release signature for $relative" }
    $match = [regex]::Match($signatures[0].Name, '\.dcac_(?<build>[^_.]+\.[^_.]+\.[^_.]+)(?:_dcac_(?:dedicated_test|storage_probe|terrain_survey))?\.bisign$')
    if (!$match.Success) { throw "Could not identify build from $($signatures[0].Name)" }
    [pscustomobject]@{
        path = $relative
        build = $match.Groups['build'].Value
        sha256 = (Get-FileHash -LiteralPath $pbo.FullName).Hash
    }
}
$build = $files[0].build
if (@($files | Where-Object build -ne $build).Count) { throw 'The campaign and test addons are from different builds.' }

$cases = foreach ($district in @($false, $true)) {
    foreach ($preset in 0..2) {
        [pscustomobject]@{
            name = ('{0}-{1}' -f @('observer','district')[[int]$district], @('neutral','us-afrf','us-pla')[$preset])
            preset = $preset
            district = $district
        }
    }
}

function Read-PassingEvidence($case, [string]$path) {
    $rpt = Get-Item -LiteralPath $path
    $cfg = Get-Content -LiteralPath (Join-Path $rpt.Directory.Parent.FullName 'server.cfg') -Raw
    if ($cfg -notmatch "DCAC_CommandMode\s*=\s*1\s*;" -or
        $cfg -notmatch "DCAC_TheaterPreset\s*=\s*$($case.preset)\s*;" -or
        $cfg -notmatch "DCAC_DistrictPlanner\s*=\s*$([int]$case.district)\s*;") { return }
    $lines = @(Get-Content -LiteralPath $rpt.FullName)
    foreach ($file in $files[0..1]) {
        $pboPath = Join-Path $mod $file.path
        $pattern = [regex]::Escape("$pboPath - $build") + '\s*$'
        if (!($lines -match $pattern)) { return }
    }
    if ($lines -match '\[DCAC TEST\] FAIL:|Error in expression <|Error position: <') { return }
    $pass = @($lines -match '\[DCAC TEST\] PASS:')
    if (!($pass -match '\[DCAC TEST\] PASS: dedicated Altis startup, campaign suite and empty-server stasis')) { return }
    if ($case.district -and !($pass -match '\[DCAC TEST\] PASS: live district mandates')) { return }
    if ($case.preset -and !($pass -match "live theater preset $($case.preset)\s*`"?$")) { return }
    [pscustomobject]@{ rpt = $rpt.FullName; lines = $pass }
}

$root = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RunRoot)
$sweep = Join-Path $root ("dcac-sweep-$build-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $sweep -Force | Out-Null
$recordPath = Join-Path $sweep 'results.json'
$record = [ordered]@{
    build = $build
    package = $mod
    files = $files
    startedUtc = [DateTime]::UtcNow.ToString('o')
    results = @()
}
Write-Host "Sweep record: $recordPath"
# Restart cases need the complete sequence from one fresh profile.
$additional = [ordered]@{
    'survey-altis' = @{ TerrainSurvey = $true }
    'survey-stratis' = @{ TerrainSurvey = $true; Terrain = 'Stratis' }
    'terrain-altis' = @{ TerrainSlots = $true }
    'terrain-stratis' = @{ TerrainSlots = $true; Terrain = 'Stratis' }
    'district-handoff' = @{ DistrictSlot = $true; TheaterPreset = 1 }
    'command-map' = @{ CommandPrototype = $true }
    'gravia-engagement' = @{ GraviaEngagement = $true }
    'alpha-bravo' = @{ CampaignSlots = $true }
    'storage-recovery' = @{}
}
foreach ($name in $additional.Keys) {
    $caseRoot = Join-Path $sweep $name
    $result = [ordered]@{ name = $name; status = 'FAIL'; source = 'run'; reports = @(); error = $null }
    try {
        $options = $additional[$name]
        if ($name -eq 'storage-recovery') {
            & (Join-Path $PSScriptRoot 'Run-StorageProbe.ps1') -ServerExe $server -ModPath $mod -Port $Port -RunRoot $caseRoot | Write-Host
        } else {
            & (Join-Path $PSScriptRoot 'Run-DedicatedSmoke.ps1') -ServerExe $server -ModPath $mod -Port $Port `
                -RunRoot $caseRoot -TimeoutSeconds $TimeoutSeconds @options | Write-Host
        }
        $result.status = 'PASS'
    } catch {
        $result.error = $_.Exception.Message
    }
    $result.reports = @(Get-ChildItem -LiteralPath $caseRoot -Recurse -Filter '*.rpt' -File -ErrorAction SilentlyContinue | ForEach-Object {
        [pscustomobject]@{ rpt = $_.FullName; lines = @(Select-String -LiteralPath $_.FullName -Pattern '\[DCAC (?:TEST|HANDOFF|SLOT TEST|STORAGE|TERRAIN|SURVEY TEST)\] (?:PASS|FAIL|STAGED|DETECTED):' | ForEach-Object Line) }
    })
    $record.results += [pscustomobject]$result
    $record | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $recordPath -Encoding UTF8
    Write-Host "$($result.status) $name"
}
foreach ($case in $cases) {
    $result = [ordered]@{ name = $case.name; status = 'FAIL'; source = 'run'; rpt = $null; lines = @(); error = $null }
    $caseRoot = Join-Path $sweep $case.name
    try {
        $evidence = $null
        foreach ($path in $PriorRpt) {
            $evidence = Read-PassingEvidence $case $path
            if ($evidence) {
                $result.source = 'prior RPT'
                break
            }
        }
        if (!$evidence) {
            & (Join-Path $PSScriptRoot 'Run-DedicatedSmoke.ps1') -ServerExe $server -ModPath $mod -Port $Port `
                -TimeoutSeconds $TimeoutSeconds -TheaterPreset $case.preset -DistrictPlanner:$case.district -RunRoot $caseRoot |
                Write-Host
            $rpt = Get-ChildItem -LiteralPath $caseRoot -Filter '*.rpt' -Recurse -File | Select-Object -First 1
            if (!$rpt) { throw 'No RPT was produced.' }
            $evidence = Read-PassingEvidence $case $rpt.FullName
            if (!$evidence) { throw 'RPT did not confirm the release and expected scenario results.' }
        }
        $result.status = 'PASS'
        $result.rpt = $evidence.rpt
        $result.lines = $evidence.lines
    } catch {
        $result.error = $_.Exception.Message
        if (Test-Path -LiteralPath $caseRoot) {
            $rpt = Get-ChildItem -LiteralPath $caseRoot -Filter '*.rpt' -Recurse -File | Select-Object -First 1
            if ($rpt) {
                $result.rpt = $rpt.FullName
                $result.lines = @(Get-Content -LiteralPath $rpt.FullName | Where-Object {
                    $_ -match '\[DCAC TEST\] (PASS|FAIL):|Error in expression <|Error position: <'
                })
            }
        }
    }
    $record.results += [pscustomobject]$result
    $record | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $recordPath -Encoding UTF8
    Write-Host "$($result.status) $($case.name) [$($result.source)]"
}
if ($record.results.status -contains 'FAIL') { throw "Verification sweep failed. See $recordPath" }
Write-Output $recordPath
