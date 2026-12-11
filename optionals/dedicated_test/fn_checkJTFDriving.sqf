private _state = DCAC_campaign;
private _session = DCAC_session;
private _runtime = DCAC_engagementRuntime;
private _teams = _state get "jtfDeployments";
private _formations = _state get "formations";
private _orders = _state get "orders";
private _ids = ["bradley", "aav"];
private _check = {
    params ["_ok", "_why"];
    if (!_ok) then {throw ("Live driving: " + _why)};
};
private _fresh = (_state get "clock") == 0;
if (_fresh) then {
    [_state, 77, "claim", 0, ""] call DCAC_fnc_commandOrder;
    {
        private _response = [_state, 77, "deploy", 1, _x] call DCAC_fnc_commandOrder;
        [_response == ("Deployment accepted: deploy_" + _x), "order rejected"] call _check;
    } forEach _ids;
};

[_state, _runtime, false, false] call DCAC_fnc_updateJTF;
private _groups = _runtime get "jtfGroups";
[count _groups == 2, "did not spawn both teams"] call _check;
private _origins = [];
// Newly recreated vehicles may need another engine frame to register a network ID.
private _trackDeadline = diag_tickTime + 8;
private _missing = [];
waitUntil {
    uiSleep 0.25;
    private _tracks = ([_state, _runtime] call DCAC_fnc_commandSnapshot) select 1;
    _missing = _ids select {
        private _key = "jtf_" + _x;
        private _vehicle = ((_groups get _x) select 1) select 0;
        private _index = _tracks findIf {(_x select 0) == _key};
        _index < 0 || {objectFromNetId ((_tracks select _index) select 1) isNotEqualTo _vehicle}
    };
    _missing isEqualTo [] || {diag_tickTime >= _trackDeadline}
};
[_missing isEqualTo [], format ["command map did not resolve the live vehicles: %1", _missing]] call _check;
private _roster = [_state] call DCAC_fnc_jtfTeams;
private _expectedHulls = createHashMapFromArray (_roster apply {[_x select 0, _x select 4]});
private _legacy = createHashMapFromArray [["jtfClimate", "arid"]];
[(([_legacy] call DCAC_fnc_jtfTeams) select 1) select 4 == "DCAC_JTF_Marines_AAV",
    "legacy arid slots must retain their original AAV class"] call _check;
private _temperate = configFile >> "CfgVehicles" >> "DCAC_JTF_Army_Bradley";
private _arid = configFile >> "CfgVehicles" >> "DCAC_JTF_Army_Bradley_Arid";
[configName inheritsFrom _temperate == "RHS_M2A3_BUSKI_wd" &&
    {configName inheritsFrom _arid == "RHS_M2A3_BUSKI"} &&
    {getArray (_arid >> "hiddenSelectionsTextures") isNotEqualTo getArray (_temperate >> "hiddenSelectionsTextures")},
    "arid and temperate configurations did not resolve distinct RHS textures"] call _check;
{
    private _order = _orders get ("deploy_" + _x);
    (_groups get _x) params ["_group", "_hulls", "_destination"];
    private _vehicle = _hulls select 0;
    [typeOf _vehicle == (_expectedHulls get _x) && {getText (configOf _vehicle >> "icon") != ""},
        "wrong team climate class or missing map icon"] call _check;
    diag_log format ["[DCAC JTF LIVE TEST] %1 climate=%2 class=%3", _x, _state get "jtfClimate", typeOf _vehicle];
    [waypointType [_group, currentWaypoint _group] == "MOVE" && {!isNull driver _vehicle},
        "vehicle lacked a driver or MOVE waypoint"] call _check;
    [(_order get "status") == "driving" && {!(_x in (_state get "pendingMoves"))} &&
        {(_vehicle distance2D _destination) > 100}, "order completed before reaching destination"] call _check;
    [count crew _vehicle == 7, "mechanized team did not ride together"] call _check;
    _origins pushBack getPosATL _vehicle;
    if (!_fresh) then {
        private _prior = (((_teams get _x) get "snapshot") select 0) select 0;
        [_vehicle distance2D (_prior select 1) < 5, "mid-route position not restored"] call _check;
    };
} forEach _ids;

if (_fresh) exitWith {
    // Let the actual AI drive in this test fixture even though no client is connected.
    // The production sampler still sees an empty server and leaves order completion paused.
    {
        (_groups get _x) params ["_group", "_hulls"];
        {_x enableSimulationGlobal true} forEach (_hulls + units _group);
    } forEach _ids;
    private _deadline = diag_tickTime + 85;
    private _progress = 0;
    waitUntil {
        uiSleep 1;
        _progress = 0;
        {
            private _hull = ((_groups get _x) select 1) select 0;
            if (_hull distance2D (_origins select _forEachIndex) > 65) then {_progress = _progress + 1};
        } forEach _ids;
        _progress == 2 || {diag_tickTime >= _deadline}
    };
    [_progress == 2, format ["only %1 vehicles drove 65 m", _progress]] call _check;
    [_state, 35] call DCAC_fnc_tickFront;
    [_state, _runtime, true, false] call DCAC_fnc_updateJTF;
    [[_state, _session] call DCAC_fnc_saveCampaignSlot, "mid-route save failed"] call _check;
    diag_log "[DCAC JTF LIVE TEST] PASS: AI drove and both orders saved mid-route";
};

[_state, 90] call DCAC_fnc_tickFront;
[([_state, _runtime] call DCAC_fnc_updateJTF) isEqualTo [], "timer completed a physical order"] call _check;
{
    (_groups get _x) params ["_group", "_hulls", "_destination"];
    private _vehicle = _hulls select 0;
    private _driver = driver _vehicle;
    moveOut _driver;
    _vehicle setPosATL _destination;
    [([_state, _runtime] call DCAC_fnc_updateJTF) isEqualTo [], "empty vehicle completed an order"] call _check;
    _driver moveInDriver _vehicle;
    [([_state, _runtime] call DCAC_fnc_updateJTF) isEqualTo ["deploy_" + _x],
        "crewed vehicle did not complete its order on arrival"] call _check;
    [((_teams get _x) get "stock") == 0 && {((_formations get ("jtf_" + _x)) get "activeOrder") == ""},
        "arrival changed stock or held the order lock"] call _check;
} forEach _ids;
[([_state, _runtime, true] call DCAC_fnc_updateJTF) isEqualTo [], "arrival replayed"] call _check;
[[_state, _session] call DCAC_fnc_saveCampaignSlot, "delivered save failed"] call _check;
diag_log "[DCAC JTF LIVE TEST] PASS: route restored and arrival required a crewed vehicle";
