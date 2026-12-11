[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ServerExe,
    [string]$ModPath = (Join-Path $PSScriptRoot '@dcac'),
    [ValidateRange(1024, 65530)][int]$Port = 24820,
    [ValidateRange(60, 900)][int]$TimeoutSeconds = 240,
    [ValidateRange(0, 2)][int]$TheaterPreset = 0,
    [switch]$DistrictPlanner,
    [switch]$DistrictSlot,
    [ValidateSet('Altis', 'Stratis')][string]$Terrain = 'Altis',
    [switch]$TerrainSlots,
    [switch]$TerrainSurvey,
    [switch]$CommandPrototype,
    [switch]$GraviaEngagement,
    [switch]$CampaignSlots,
    [switch]$JTFDeployment,
    [switch]$JTFDriving,
    [ValidateSet(0, 1, 2, 3, 4)][int]$JTFClimate = 2,
    [string[]]$JTFMods = @(),
    [string]$RunRoot = [IO.Path]::GetTempPath()
)
$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ServerExe).Path
$mod = (Resolve-Path -LiteralPath $ModPath).Path
$testMod = Join-Path $mod 'optionals/@dcac_dedicated_test'
foreach ($pbo in @((Join-Path $mod 'addons/dcac_campaign.pbo'), (Join-Path $testMod 'addons/dcac_dedicated_test.pbo'))) {
    if (!(Test-Path -LiteralPath $pbo -PathType Leaf)) { throw "Missing test package file: $pbo" }
}
$serverMods = $testMod
if ($TerrainSurvey) {
    $surveyMod = Join-Path $mod 'optionals/@dcac_terrain_survey'
    if (!(Test-Path -LiteralPath (Join-Path $surveyMod 'addons/dcac_terrain_survey.pbo') -PathType Leaf)) {
        throw 'Missing terrain survey package.'
    }
    $serverMods = "$testMod;$surveyMod"
}
$run = Join-Path $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RunRoot) ('dcac-smoke-' + [guid]::NewGuid().ToString('N'))
$profile = Join-Path $run 'profile'
$config = Join-Path $run 'server.cfg'
if ($DistrictSlot) {
    if ($PSBoundParameters.ContainsKey('TheaterPreset') -and $TheaterPreset -ne 1) { throw 'The district slot fixture requires theater preset 1.' }
    $TheaterPreset = 1
}
if ($Terrain -eq 'Stratis' -and !$TerrainSlots -and !$TerrainSurvey) { throw 'Use -TerrainSlots or -TerrainSurvey for the Stratis fixture.' }
$launchMods = @($mod)
if ($JTFDriving) { $JTFDeployment = $true }
if ($JTFDeployment) {
    if ($Terrain -ne 'Altis' -or !$JTFMods.Count -or $TerrainSurvey -or $TerrainSlots -or $DistrictSlot -or $CampaignSlots -or $GraviaEngagement) {
        throw 'Use the Altis JTF fixture by itself and supply all JTF dependency paths with -JTFMods.'
    }
    $launchMods += @($JTFMods | ForEach-Object { (Resolve-Path -LiteralPath $_).Path })
}
$template = if ($Terrain -eq 'Altis') { 'DCAC_Front.Altis' } else { 'DCAC_Stratis.Stratis' }
$commandMode = if ($DistrictSlot -or $JTFDeployment) { 2 } elseif ($CampaignSlots -or $TerrainSlots -or $TerrainSurvey) { 0 } elseif ($GraviaEngagement) { 3 } elseif ($CommandPrototype) { 2 } else { 1 }
New-Item -ItemType Directory -Path $profile -Force | Out-Null
function Invoke-SmokeStage([int]$Slot, [string]$Expected) {
    $previousReports = @(Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File | ForEach-Object FullName)
    @"
hostname = "DCAC isolated smoke test";
password = "$([guid]::NewGuid().ToString('N'))";
persistent = 1;
class Missions {
    class Front {
        template = "$template";
        difficulty = "Regular";
        class Params { DCAC_CommandMode = $commandMode; DCAC_CampaignSlot = $Slot; DCAC_SiteLayout = $([int]$TerrainSlots.IsPresent); DCAC_TheaterPreset = $TheaterPreset; DCAC_DistrictPlanner = $([int]($DistrictPlanner -or $DistrictSlot)); DCAC_JTFDeployments = $([int]$JTFDeployment.IsPresent + [int]$JTFDriving.IsPresent); DCAC_JTFClimate = $JTFClimate; };
    };
};
"@ | Set-Content -LiteralPath $config -Encoding ASCII
    # Quote each complete argument for Windows PowerShell's Start-Process.
    $serverArgs = @("-config=$config", "-profiles=$profile", '-name=DCACSmoke',
        '-ip=127.0.0.1', "-port=$Port", "-mod=$($launchMods -join ';')", "-serverMod=$serverMods", '-autoInit')
    $arguments = ($serverArgs | ForEach-Object { '"' + $_ + '"' }) -join ' '
    Write-Host "Smoke-test RPT directory: $profile"
    $process = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe -Parent) -ArgumentList $arguments -WindowStyle Hidden -PassThru
    try {
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
            $log = Get-ChildItem -LiteralPath $profile -Recurse -Filter '*.rpt' -File |
                Where-Object FullName -NotIn $previousReports | Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($log) {
                $report = Get-Content -LiteralPath $log.FullName -Raw -ErrorAction SilentlyContinue
                if ($report -match '(?im)\[DCAC (?:TEST|SURVEY)\] FAIL:[^\r\n]*|\[DCAC SAVE\][^\r\n]*startup blocked[^\r\n]*|Error in expression <|Error position: <') {
                    throw "Arma reported an error: $($Matches[0]). See $($log.FullName)"
                }
                if ($report -match [regex]::Escape($Expected)) {
                    if ($report -notmatch ("\[DCAC\] Mission mode=" + $commandMode + '"')) {
                        throw "Expected mission mode $commandMode. See $($log.FullName)"
                    }
                    Write-Output "PASS. Engine RPT: $($log.FullName)"
                    if ($Slot -or $TerrainSurvey) { Select-String -LiteralPath $log.FullName -SimpleMatch $Expected | ForEach-Object Line }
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
}

if ($JTFDriving) {
    Invoke-SmokeStage 1 '[DCAC JTF LIVE TEST] PASS: AI drove and both orders saved mid-route'
    Invoke-SmokeStage 1 '[DCAC JTF LIVE TEST] PASS: route restored and arrival required a crewed vehicle'
} elseif ($JTFDeployment) {
    Invoke-SmokeStage 1 '[DCAC JTF TEST] PASS: two deployments saved en route'
    Invoke-SmokeStage 1 '[DCAC JTF TEST] PASS: pending orders arrived once with their teams'
    Invoke-SmokeStage 1 '[DCAC JTF TEST] PASS: delivered teams and inventory restored once'
} elseif ($TerrainSurvey) {
    Invoke-SmokeStage 0 "[DCAC SURVEY TEST] PASS: terrain=$Terrain slot= source=scan"
    Invoke-SmokeStage 2 "[DCAC SURVEY TEST] PASS: terrain=$Terrain slot=$($Terrain.ToLowerInvariant())_bravo source=cache"
    Invoke-SmokeStage 0 "[DCAC SURVEY TEST] PASS: terrain=$Terrain slot= source=scan"
} elseif ($TerrainSlots) {
    Invoke-SmokeStage 1 "[DCAC TERRAIN] PASS: $Terrain Alpha saved 23"
    Invoke-SmokeStage 2 "[DCAC TERRAIN] PASS: $Terrain Bravo isolated"
    Invoke-SmokeStage 1 "[DCAC TERRAIN] PASS: $Terrain Alpha restored 23"
} elseif ($DistrictSlot) {
    Invoke-SmokeStage 1 '[DCAC HANDOFF] PASS: reserved'
    Invoke-SmokeStage 1 '[DCAC HANDOFF] PASS: dispatched'
    Invoke-SmokeStage 1 '[DCAC HANDOFF] PASS: arrived'
} elseif ($CampaignSlots) {
    Invoke-SmokeStage 1 '[DCAC SLOT TEST] PASS: Alpha departure'
    Invoke-SmokeStage 2 '[DCAC SLOT TEST] PASS: Bravo opening state isolated'
    Invoke-SmokeStage 1 '[DCAC SLOT TEST] PASS: Alpha restart'
    Invoke-SmokeStage 2 '[DCAC SLOT TEST] PASS: Bravo opening state isolated'
} else {
    Invoke-SmokeStage 0 '[DCAC TEST] PASS: dedicated Altis startup, campaign suite and empty-server stasis'
}
