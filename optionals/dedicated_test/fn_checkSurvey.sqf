private _deadline = diag_tickTime + 60;
waitUntil {uiSleep 0.1; !isNil "DCAC_terrainSurvey" || {diag_tickTime >= _deadline}};
if (isNil "DCAC_terrainSurvey") then {throw "terrain survey did not complete"};
DCAC_terrainSurvey params ["_source", "_inventory", "_result"];
_result params ["_candidates", "_unmatched"];
if (_candidates isEqualTo [] || {_unmatched isEqualTo []}) then {throw "missing live terrain survey evidence"};
if ((_candidates findIf {(_x select 0) == "airfield"}) < 0) then {throw "airfield model was missed"};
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
} else {
    profileNamespace setVariable [_key + "_warm",true];
};
saveProfileNamespace;
diag_log format ["[DCAC SURVEY TEST] PASS: terrain=%1 slot=%2 source=%3", worldName, _slot, _source];
