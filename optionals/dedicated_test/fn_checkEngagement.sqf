private _require = {
    params ["_ok", "_name"];
    if (!_ok) then {throw format ["Engagement test: %1", _name]};
};
private _state = ["engagement_acceptance"] call DCAC_fnc_newAltisFront;
_state set ["engagementEnabled", true];
private _runtime = createHashMap;
[_state] call DCAC_fnc_startWarMasters;
[_state, 29] call DCAC_fnc_tickFront;
[!("engagement" in _state), "starts only after arrivals"] call _require;
[count ([_state, 50] call DCAC_fnc_tickFront) == 2, "one arrival per reserve across skipped ticks"] call _require;
private _engagement = _state get "engagement";
private _roster = _engagement get "roster";
private _center = +(_engagement get "center");
_center pushBack 0;
private _ground = [[_center, false]];
private _pilot = [[_center vectorAdd [2500, 0, 200], true]];
private _far = [[_center vectorAdd [4000, 0, 0], true]];
private _survivorId = "west_reserve_1";
private _deadId = "west_reserve_2";
private _survivor = _roster get _survivorId;
private _dead = _roster get _deadId;
[count _roster == 8 && {(_engagement get "started") == 30} &&
    {abs (((_survivor get "position") select 0) - ((_center select 0) - 115 + 50 * 20 / 45)) < 0.01},
    "virtual opening approach"] call _require;
[!([_state, "conflict", "west_reserve", "west_depot", 80] call DCAC_fnc_scheduleMove), "one assignment while engaged"] call _require;
private _class = _dead get "class";
_dead set ["class", "DCAC_Test_Missing"];
[_state, _runtime, _ground, true] call DCAC_fnc_updateEngagement;
uiSleep 0.1;
[(_engagement get "mode") == "virtual" && {count _runtime == 0} &&
    {({!isNil {_x getVariable "DCAC_engagementMember"}} count allUnits) == 0},
    "partial spawn cleanup"] call _require;
_dead set ["class", _class];
[_state, _runtime, _ground + _pilot, true] call DCAC_fnc_updateEngagement;
[(_engagement get "generation") == 1 && {count (_runtime get "units") == 8}, "first materialization"] call _require;
private _units = _runtime get "units";
{_y disableAI "ALL"} forEach _units;
private _unit = _units get _survivorId;
private _west = (_state get "formations") get "west_reserve";
private _position = (_survivor get "position") vectorAdd [-12, 10, 0];
_position set [2, getTerrainHeightASL _position];
_unit setPosASL _position;
_unit setDir 135;
_unit setDamage 0.35;
(_units get _deadId) setDamage 1;
uiSleep 0.1;
[_state, 150] call DCAC_fnc_tickFront;
[_state, _runtime, _pilot, true] call DCAC_fnc_updateEngagement;
[(_engagement get "mode") == "live" && {(_engagement get "generation") == 1} &&
    {(_units get _survivorId) isEqualTo _unit}, "pilot alone retains objects"] call _require;
[_state, _runtime, _far, true] call DCAC_fnc_updateEngagement;
[_state, 239] call DCAC_fnc_tickFront;
[_state, _runtime, _far, true] call DCAC_fnc_updateEngagement;
[(_engagement get "mode") == "live", "stays live during grace"] call _require;
[_state, _runtime, _ground, true] call DCAC_fnc_updateEngagement;
[!("retireAt" in _engagement), "return cancels grace"] call _require;
[_state, _runtime, _far, true] call DCAC_fnc_updateEngagement;
[_state, 329] call DCAC_fnc_tickFront;
[_state, _runtime, _far, true] call DCAC_fnc_updateEngagement;
uiSleep 0.1;
[(_engagement get "mode") == "virtual" && {count _runtime == 0} &&
    {({!isNull _x} count (values _units)) == 0} && {!(_dead get "alive")} &&
    {(_west get "personnel") == 31}, "snapshot and exactly one casualty"] call _require;
[[_state, "engagement_acceptance", 3] call DCAC_fnc_validateCampaign,
    "virtual engagement is eligible for a campaign checkpoint"] call _require;
private _checkUnit = {
    private _restored = (_runtime get "units") get _survivorId;
    [(getPosASL _restored distance2D _position) < 2 &&
        {abs ((getPosASL _restored select 2) - (_position select 2)) < 1} &&
        {abs (damage _restored - 0.35) < 0.02} && {abs (getDir _restored - 135) < 5},
        "survivor position, facing and damage restored"] call _require;
    [count (_runtime get "units") == 7 && {!(_deadId in (_runtime get "units"))},
        "same roster without casualty"] call _require;
};
[_state, _runtime, _ground, true] call DCAC_fnc_updateEngagement;
call _checkUnit;
[_state, 1, _survivorId] call DCAC_fnc_recordEngagementLoss;
[_state, 2, _deadId] call DCAC_fnc_recordEngagementLoss;
[(_west get "personnel") == 31, "old generation and duplicate deaths ignored"] call _require;
[_state, _runtime, [], false] call DCAC_fnc_updateEngagement;
[_state, _runtime, [], false] call DCAC_fnc_updateEngagement;
[(_engagement get "mode") == "virtual" && {count _runtime == 0} && {(_state get "clock") == 329},
    "last human freezes immediately"] call _require;
[_state, _runtime, _ground, true] call DCAC_fnc_updateEngagement;
call _checkUnit;
{
    if (((_roster get _x) get "formation") == "east_reserve") then {_y setDamage 1};
} forEach (_runtime get "units");
[_state, _runtime, _ground, true] call DCAC_fnc_updateEngagement;
uiSleep 0.1;
[(_engagement get "mode") == "resolved" && {count _runtime == 0} &&
    {[_state, "return", "west_reserve", "west_depot", 360] call DCAC_fnc_scheduleMove},
    "elimination resolves engagement and releases formation"] call _require;
diag_log "[DCAC TEST] PASS: Gravia virtual/live handoff, position, damage and casualty persistence, air coverage and commitment release";
true
