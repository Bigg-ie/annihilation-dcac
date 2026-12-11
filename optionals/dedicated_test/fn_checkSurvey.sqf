private _deadline = diag_tickTime + 60;
waitUntil {uiSleep 0.1; !isNil "DCAC_terrainSurvey" || {diag_tickTime >= _deadline}};
if (isNil "DCAC_terrainSurvey") then {throw "terrain survey did not complete"};
DCAC_terrainSurvey params ["_source", "_inventory", "_result"];
private _fixtures = [
    ["GdtGrassDry", [], "arid"],
    ["GdtBeach", ["a3\vegetation_f_exp\tree\t_cocos_f.p3d"], ""],
    ["GdtGrass", [], "temperate"],
    ["GdtGrass", ["a3\vegetation_f_exp\tree\t_ficus_big_f.p3d"], "tropical"],
    ["GdtSnow", ["a3\vegetation_f_exp\tree\t_ficus_big_f.p3d"], "arctic"],
    ["CustomUnknown", [], ""]
];
{
    _x params ["_surface", "_models", "_expected"];
    if (([_surface, _models] call DCAC_fnc_climateSample) != _expected) then {
        throw format ["climate sample expected %1 from %2", _expected, _surface];
    };
} forEach _fixtures;
{
    _x params ["_votes", "_expected"];
    if (([createHashMapFromArray _votes, 100] call DCAC_fnc_climateVote) != _expected) then {
        throw format ["climate vote expected %1 from %2", _expected, _votes];
    };
} forEach [
    [[["arid", 55], ["temperate", 35]], "arid"],
    [[["temperate", 71], ["arctic", 6]], "temperate"],
    [[["tropical", 52], ["temperate", 33]], "tropical"],
    [[["arctic", 66], ["temperate", 12]], "arctic"],
    [[["temperate", 31], ["arid", 31]], ""],
    [[["tropical", 5]], ""]
];
(call DCAC_fnc_scanTerrainClimate) params ["_climate", "_climateSource", "_votes", "_land"];
if (_climate != "arid" || {_climateSource != _source} || {_land < 12} ||
    {(DCAC_campaign getOrDefault ["terrainClimate", ""]) != _climate}) then {
    throw format ["%1 climate mismatch: %2/%3, expected arid/%4 with land coverage; votes=%5",
        worldName, _climate, _climateSource, _source, _votes];
};
diag_log format ["[DCAC CLIMATE TEST] PASS: %1 automatic arid assignment from %2", worldName, _climateSource];

_result params ["_candidates", "_unmatched"];
if (_candidates isEqualTo [] || {_unmatched isEqualTo []}) then {throw "missing live terrain survey evidence"};
private _liveAirfields = _candidates select {(_x select 0) == "airfield"};
private _liveRunways = {count _x == 6} count _liveAirfields;
private _expectedRunways = [1,6] select (worldName == "Altis");
if (_liveRunways != _expectedRunways || {count _liveAirfields != _expectedRunways}) then {
    throw format ["expected %1 configured airfields, got %2 with runways and %3 total", _expectedRunways, _liveRunways, count _liveAirfields];
};
private _runways = [
    ["CfgWorlds/Test/ilsPosition", [1000,1000], [[1000,1000],[1700,1000]], [0,0.08,1]],
    ["CfgWorlds/Test/SecondaryAirports/Strip/ilsPosition", [2100,1000], [[2100,1000]], [1,0.08,0]],
    ["CfgWorlds/Test/SecondaryAirports/Bare/ilsPosition", [5000,5000], [[5000,5000]], [1,0.08,0]]
];
private _runwayModels = createHashMapFromArray [
    ["a3\structures_f\ind\airport\airport_tower_f.p3d", [[1675,1010],[7000,7000]]],
    ["a3\structures_f\ind\airport\airport_center_f.p3d", [[1730,1000],[2030,1000],[1550,1450]]],
    ["ca\structures_e\mil\mil_hangar_ep1.p3d", [[1650,1010],[9000,9000]]]
];
private _airfields = [_runwayModels, "Test", [], _runways] call DCAC_Survey_fnc_classify;
_airfields params ["_airfieldSites", "_airfieldUnmatched"];
if (count _airfieldSites != 4 || {(_airfieldSites apply {count (_x select 2)}) isNotEqualTo [5,2,1,1]} ||
    {count _airfieldUnmatched != 1} || {(_airfieldUnmatched select 0 select 2) isNotEqualTo [9000,9000]}) then {
    throw "runway-only, merged airport buildings, CUP hangar exclusion or model-only fallback failed";
};
diag_log format ["[DCAC SURVEY TEST] PASS: %1 configured %2 airfields and runway evidence grouping", _liveRunways, worldName];

private _towns = _candidates select {(_x select 0) == "town"};
if (_towns isEqualTo [] || {(_towns findIf {(_x select 5 select 3) <= 0}) >= 0} ||
    {worldName == "Altis" && {(_towns findIf {"fuel_depot" in (_x select 3)}) < 0}}) then {
    throw "live settlements, initial populations or Altis local fuel missing";
};
private _townA = ["town", [1000,1000], [["Test/A",[1000,1000]]], [], "",
    ["A", "village", [[1000,1000],100,100,0,false], 120, []]];
private _townB = ["town", [1250,1000], [["Test/B",[1250,1000]]], [], "",
    ["B", "town", [[1250,1000],120,120,0,false], 450, []]];
private _townModels = createHashMapFromArray [
    ["a3\structures_f\ind\fuelstation_small\fs_feed_f.p3d", [[1200,1000],[1370,1000],[1800,1000]]],
    ["ca\misc\fuel_tank_big.p3d", [[1000,1000]]],
    ["a3\structures_f\ind\factory\factory_main_f.p3d", [[950,1050]]],
    ["ca\structures\house\church_05r\church_05r.p3d", [[1000,1010]]]
];
private _townResult = ([_townModels, "Test", [[1000,1000]], [], [_townA,_townB]] call DCAC_Survey_fnc_classify) select 0;
private _classifiedTowns = _townResult select {(_x select 0) == "town"};
private _settledTiers = _classifiedTowns apply {_x select 4};
private _standaloneTiers = (_townResult select {(_x select 0) == "fuel_depot"}) apply {_x select 4};
if (_settledTiers isNotEqualTo ["", "minor"] ||
    {_standaloneTiers isNotEqualTo ["major", "minor"]} ||
    {(_classifiedTowns select 1 select 5 select 4) isNotEqualTo [[1200,1000],[1370,1000]]} ||
    {(_classifiedTowns select 1 select 5 select 3) != 450} ||
    {(_townB select 3) isNotEqualTo []} ||
    {(_townResult findIf {(_x select 0) == "civic_landmark" && {(_x select 3) isEqualTo []}}) < 0}) then {
    throw "town fuel attachment, standalone depot, population or neutral landmark rules failed";
};
diag_log format ["[DCAC SURVEY TEST] PASS: %1 named %2 settlements, initial population and minor fuel attachment", count _towns, worldName];

private _airportTown = ["town", [10541.9,14719], [["CfgWorlds/Ivanivokova/Names/Item53",[10541.9,14719]]], [], "",
    ["Ivanivkova intl. Airport","village",[[10541.9,14719],94,94,0,false],120,[]]];
private _baseTown = ["town", [11883.8,20826.5], [["CfgWorlds/Ivanivokova/Names/Item51",[11883.8,20826.5]]], [], "",
    ["Military Storage Base","village",[[11883.8,20826.5],94,94,0,false],120,[]]];
private _ivanModels = createHashMapFromArray [
    ["a3\structures_f_exp\infrastructure\airports\airport_02_terminal_f.p3d", [[10535.9,14839]]],
    ["ca\misc\fuel_tank_big.p3d", [[11792.1,20795.1]]]
];
private _ivanSites = ([_ivanModels, "Ivanivokova", [], [], [_airportTown,_baseTown]] call DCAC_Survey_fnc_classify) select 0;
private _ivanOtherTerrain = ([_ivanModels, "Altis", [], [], [_airportTown,_baseTown]] call DCAC_Survey_fnc_classify) select 0;
if ((_ivanSites apply {_x select 0}) isNotEqualTo ["airfield","fuel_depot","military_installation"] ||
    {count (_ivanSites select 0 select 2) != 2} || {count _ivanOtherTerrain != 3} ||
    {(_ivanSites select 2 select 5 select 3) != "minor"} ||
    {(_ivanSites select 2 select 3) isNotEqualTo []}) then {
    throw "reviewed Ivanivkova airport or base correction failed";
};
private _largeBaseTown = ["town", [21145.5,10828.2], [["CfgWorlds/Ivanivokova/Names/Item50",[21145.5,10828.2]]], [], "",
    ["Plopka Base","village",[[21145.5,10828.2],300,110,0,false],120,[]]];
private _largeBaseResult = ([createHashMap, "Ivanivokova", [], [], [_largeBaseTown]] call DCAC_Survey_fnc_classify) select 0;
if (count _largeBaseResult != 1 || {(_largeBaseResult select 0 select 0) != "military_installation"} ||
    {(_largeBaseResult select 0 select 5 select 3) != "major"}) then {
    throw "major military installation footprint was not recognized";
};
diag_log "[DCAC SURVEY TEST] PASS: minor and major military installation footprint tiers";
private _fuelSite = ["fuel_depot", [21150,10830], [["fuel",[21150,10830]]], ["fuel_depot"], "major"];
private _outside = ["fuel_depot", [21500,10830], [["fuel",[21500,10830]]], ["fuel_depot"], "minor"];
private _mergedInstallation = [_largeBaseResult + [_fuelSite, _outside], "Ivanivokova"] call DCAC_Survey_fnc_mergeInstallationFuel;
if (count _mergedInstallation != 2 || {(_mergedInstallation select 1) isNotEqualTo _outside} ||
    {(_mergedInstallation select 0 select 3) isNotEqualTo ["fuel_depot"]} ||
    {(_mergedInstallation select 0 select 5 select 4) isNotEqualTo [[[21150,10830],"major"]]}) then {
    throw "installation lost its inside fuel service or incorrectly absorbed the outside depot";
};
if (worldName == "Altis") then {
    private _station = [15297.2,17565.9];
    private _barracks = _candidates select {
        (_x select 0) == "military_installation" && {(_x select 5 select 0) == "Altis Airport Barracks"}
    };
    if (count _barracks != 1 ||
        {(_barracks select 0 select 4) != "minor"} ||
        {((_barracks select 0 select 5 select 4) findIf {(_x select 0) distance2D _station <= 5}) < 0} ||
        {(_candidates findIf {(_x select 0) == "fuel_depot" && {(_x select 1) distance2D _station <= 5}}) >= 0} ||
        {(_towns findIf {((_x select 5 select 4) findIf {_x distance2D _station <= 5}) >= 0}) >= 0}) then {
        throw "airport barracks and its fuel station did not resolve to one military POI";
    };
};
diag_log "[DCAC SURVEY TEST] PASS: reviewed airport deduplication and military installation fuel grouping";

private _jbad = createHashMapFromArray [
    ["jbad_structures\ind\ind_fuelstation\jbad_ind_fuelstation_feed.p3d", [[1020,1010],[2400,2400]]],
    ["jbad_structures\ind\ind_fuelstation\jbad_ind_fuelstation_build.p3d", [[1025,1010],[2510,2400]]],
    ["jbad_structures\ind\ind_fuelstation\jbad_ind_fuelstation_sign.p3d", [[1025,1000]]],
    ["jbad_structures\ind\ind_coltan_mine\jbad_ind_coltan_main.p3d", [[1800,1800]]],
    ["jbad_structures\ind\ind_coltan_mine\jbad_ind_coltan_conv1_10.p3d", [[1850,1800],[2000,1800]]],
    ["jbad_structures\ind\hangar_2\jbad_hangar_2.p3d", [[3060,1000],[3500,1000]]],
    ["jbad_structures\mil\jbad_mil_controltower.p3d", [[3100,1000]]],
    ["jbad_structures\generalstore\jbad_a_generalstore_01.p3d", [[1030,1030],[5000,5000]]],
    ["jbad_structures\ind\ind_oil_mine\jbad_ind_oil_pump.p3d", [[7000,7000]]],
    ["jbad_structures\ind\ind_sawmill\jbad_ind_sawmill.p3d", [[8000,8000]]],
    ["jbad_structures\ind\ind_sawmill\jbad_ind_sawmillpen.p3d", [[8070,8000]]]
];
private _jbadRunways = [["Test/ilsPosition",[3000,1000],[[3000,1000]],[0,0.08,1]]];
private _jbadResult = [_jbad,"Test",[],_jbadRunways,[_townA]] call DCAC_Survey_fnc_classify;
_jbadResult params ["_jbadSites","_jbadUnmatched"];
private _jbadEvidence = _jbadSites apply {[_x select 0,count (_x select 2)]};
_jbadEvidence sort true;
if (_jbadEvidence isNotEqualTo [
    ["airfield",3],["fuel_depot",1],["lumber_mill",2],["mine",2],["oil_extraction",1],["town",4]
] || {count _jbadUnmatched != 5} || {(_jbadUnmatched findIf {(_x select 1) != 1}) >= 0} ||
    {(_jbadSites select -1 select 3) isNotEqualTo ["fuel_depot"]}) then {
    throw "JBAD site evidence was missed, duplicated, or promoted without an anchor";
};
diag_log "[DCAC SURVEY TEST] PASS: JBAD primary models and contextual site evidence";
private _checkModels = createHashMapFromArray [
    ["ca\structures_e\ind\ind_oil_mine\ind_oil_pump_ep1.p3d", [[100,100],[380,100],[700,100],[1300,700]]],
    ["ca\structures_e\ind\ind_oil_mine\ind_oil_tower_ep1.p3d", [[410,120]]],
    ["ca\misc\fuel_tank_big.p3d", [[680,230],[2100,2200]]],
    ["ca\structures\ind_sawmill\ind_sawmill.p3d", [[100,100]]],
    ["a3\structures_f_argo\infrastructure\watersupply\reservoirtank_01_military_f.p3d", [[300,200]]],
    ["custom\factory\ind_sawmill.p3d", [[800,940]]]
];
private _checks = [_checkModels] call DCAC_Survey_fnc_classify;
_checks params ["_known", "_unknown"];
private _field = (_known select {(_x select 0) == "oil_extraction" && {count (_x select 2) == 5}}) param [0, []];
if (count _known != 4 || {_field isEqualTo []} ||
    {(_field select 3) isNotEqualTo ["oil_extraction","fuel_depot"]} ||
    {count (_known select {(_x select 0) == "oil_extraction"}) != 2} ||
    {count (_known select {(_x select 0) == "fuel_depot"}) != 1} ||
    {count (_known select {(_x select 0) == "lumber_mill"}) != 1} ||
    {count _unknown != 2}) then {
    throw "exact models, oil-field connectivity, related infrastructure or standalone depots failed";
};

{
    reverse _y;
} forEach _checkModels;
if (([_checkModels] call DCAC_Survey_fnc_classify) isNotEqualTo _checks) then {
    throw "terrain candidates changed with enumeration order";
};
// Match two differently named structures in one industry, even past 80 m.
// Leave the next compound, beyond that industry's link distance, separate.
private _industryCases = [
    ["fuel_depot", "ca\misc\fuel_tank_big.p3d", "ca\misc\fuel_tank_big.p3d", 110],
    ["lumber_mill", "ca\structures\ind_sawmill\ind_sawmill.p3d", "dbe1\models_dbe1\pila\pila.p3d", 120],
    ["mine", "ca\structures_e\ind\ind_coltan_mine\ind_coltan_main_ep1.p3d",
        "a3\structures_f_enoch\industrial\mines\mine_01_warehouse_f.p3d", 200],
    ["quarry", "ca\structures\ind_quarry\ind_quarry.p3d", "ca\structures\ind_quarry\ind_quarry.p3d", 200],
    ["industrial", "a3\structures_f\ind\factory\factory_main_f.p3d",
        "a3\structures_f_enoch\industrial\houses\factory_02_f.p3d", 150],
    ["rail_station", "ca\structures\rail\rail_station_big\rail_station_big.p3d",
        "a3\structures_f_enoch\infrastructure\railways\rail_station_big_f.p3d", 100],
    ["airfield", "a3\structures_f\ind\airport\airport_tower_f.p3d",
        "a3\structures_f_exp\infrastructure\airports\airport_01_terminal_f.p3d", 200],
    ["warehouse", "a3\structures_f_exp\industrial\port\warehouse_01_f.p3d",
        "a3\structures_f_exp\industrial\port\warehouse_02_f.p3d", 100]
];
{
    _x params ["_kind", "_first", "_second", "_gap"];
    private _models = createHashMapFromArray [[_first, [[0,0]]]];
    private _positions = _models getOrDefault [_second, []];
    _positions append [[_gap,0],[_gap + 275,0]];
    _models set [_second, _positions];
    private _sites = ([_models] call DCAC_Survey_fnc_classify) select 0;
    private _counts = _sites apply {count (_x select 2)};
    _counts sort true;
    if (_counts isNotEqualTo [1,2] ||
        {(_sites findIf {(_x select 0) != _kind}) >= 0}) then {
        throw format ["%1 structures did not produce one compound and one separate site", _kind];
    };
} forEach _industryCases;

private _factorySites = ([
    createHashMapFromArray [
        ["a3\structures_f\ind\factory\factory_main_f.p3d", [[0,0],[220,0]]],
        ["a3\structures_f_exp\industrial\port\warehouse_01_f.p3d", [[115,0]]]
    ]
] call DCAC_Survey_fnc_classify) select 0;
if (count _factorySites != 2 ||
    {count (_factorySites select {(_x select 3) isEqualTo ["industrial", "warehouse"]}) != 1}) then {
    throw "shared warehouse incorrectly bridges primary industries";
};
diag_log "[DCAC SURVEY TEST] PASS: eight industry groups and warehouse attachment without bridging";

private _chernarusModels = createHashMapFromArray [
    ["ca\misc\fuel_tank_small.p3d", [[100,100],[115,110],[125,112],[180,160]]],
    ["ca\misc\fuel_tank_big.p3d", [[194,160]]],
    ["ca\structures\ind_quarry\ind_quarry.p3d", [[12904,6267],[11000,5000]]],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_01.p3d", [[6432,2652]]],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_03.p3d", [[6463,2717]]]
];
private _chernarus = [_chernarusModels, "Chernarus"] call DCAC_Survey_fnc_classify;
_chernarus params ["_reviewedSites", "_ignoredModels"];
if (count _reviewedSites != 4 ||
    {count (_reviewedSites select {(_x select 0) == "fuel_depot" && {count (_x select 2) == 1}}) != 1} ||
    {count (_reviewedSites select {(_x select 0) == "industrial" && {count (_x select 2) == 2}}) != 1} ||
    {count (_reviewedSites select {(_x select 0) == "industrial" && {(_x select 1) isEqualTo [12904,6267]}}) != 1} ||
    {count (_reviewedSites select {(_x select 0) == "quarry"}) != 1} ||
    {count _ignoredModels != 1} || {(_ignoredModels select 0 select 1) != 4}) then {
    throw "Chernarus household tanks, mill buildings or location-specific correction failed";
};
private _otherTerrain = [_chernarusModels, "Altis"] call DCAC_Survey_fnc_classify;
if (count ((_otherTerrain select 0) select {(_x select 0) == "quarry"}) != 2) then {
    throw "Chernarus site correction leaked to another terrain";
};
private _rejectedModel = createHashMapFromArray [
    ["ca\misc\fuel_tank_big.p3d", [[6656.30,2677.52],[13003.02,6287.82],[7000,3100]]]
];
private _knownTanks = [_rejectedModel, "Chernarus"] call DCAC_Survey_fnc_classify;
if (count (_knownTanks select 0) != 1 ||
    {(_knownTanks select 1 select 0 select 1) != 2} ||
    {count (([_rejectedModel,"Altis"] call DCAC_Survey_fnc_classify) select 0) != 3}) then {
    throw "Chernarus observer exclusions did not stay local";
};
diag_log "[DCAC SURVEY TEST] PASS: residential tanks excluded and Chernarus factory correction is local";

private _parkModels = createHashMapFromArray [
    ["a3\structures_f\ind\factory\factory_main_f.p3d", [[1000,1000],[1030,1000],[1060,1000]]],
    ["ca\misc\fuel_tank_big.p3d", [[1000,1120],[1020,1130],[2000,2000],[2010,2000],[2020,2000],[2030,2000]]],
    ["ca\structures\rail\rail_station_big\rail_station_big.p3d", [[1180,1130]]],
    ["a3\structures_f_exp\industrial\port\warehouse_01_f.p3d", [[1050,1030]]],
    ["ca\structures\house\a_hospital\a_hospital.p3d", [[1080,1150]]]
];
private _parkResult = [_parkModels, "Altis", [[1000,1120],[2000,2000]]] call DCAC_Survey_fnc_classify;
private _parkSites = _parkResult select 0;
private _siteTypes = _parkSites apply {_x select 0};
private _park = (_parkSites select {(_x select 0) == "industrial_park"}) param [0, []];
private _facilities = (_park param [5, []]) param [1, []];
if (_siteTypes isNotEqualTo ["fuel_depot","hospital","industrial_park"] ||
    {count _facilities != 3} ||
    {count (_park select 2) != 7} ||
    {(_park select 3) isNotEqualTo ["fuel_depot","industrial","warehouse","rail_station"]} ||
    {(_park select 4) != "major"} || {(_parkSites select 0 select 4) != "minor"}) then {
    throw "industrial park did not replace its facilities and retain their evidence, capabilities and fuel tier";
};
private _tierDefault = ([_parkModels, "Altis"] call DCAC_Survey_fnc_classify) select 0;
if ((_tierDefault findIf {"fuel_depot" in (_x select 3) && {(_x select 4) != "minor"}}) >= 0) then {
    throw "fuel storage was promoted without reviewed approval";
};
diag_log "[DCAC SURVEY TEST] PASS: industrial park is a single POI with combined capabilities and fuel tier";

private _slot = DCAC_session get "slot";
private _key = "DCAC_terrainSurvey_" + toLower worldName;
private _record = profileNamespace getVariable [_key, []];
private _expected = if (_slot == "") then {["scan","cache"] select (profileNamespace getVariable [_key + "_warm",false])} else {"cache"};
if (_source != _expected || {count _record != 2}) then {
    throw format ["terrain survey source expected %1 got %2", _expected, _source];
};
if (_slot != "") then {
    // Simulate a previous terrain fingerprint to exercise the next boot's rebuild.
    (_record select 0) set [2,0];
    profileNamespace setVariable [_key, _record];
    profileNamespace setVariable [_key + "_warm",false];
    private _climateKey = "DCAC_terrainClimate_" + toLower worldName;
    private _climateRecord = profileNamespace getVariable [_climateKey, []];
    (_climateRecord select 0) set [0, 0];
    profileNamespace setVariable [_climateKey, _climateRecord];
} else {
    profileNamespace setVariable [_key + "_warm",true];
};
saveProfileNamespace;
diag_log format ["[DCAC SURVEY TEST] PASS: terrain=%1 slot=%2 source=%3", worldName, _slot, _source];
