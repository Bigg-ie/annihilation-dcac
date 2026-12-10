// All calls are server-local, unscheduled and use the selected mission's profile.
params ["_state", "_session"];
private _slot = _session get "slot";
private _mode = _session get "mode";
if !([_state, _slot, _mode, _session getOrDefault ["terrain", "Altis"]] call DCAC_fnc_validateCampaign) exitWith {
    diag_log format ["[DCAC SAVE] %1 rejected invalid campaign snapshot", _slot];
    false
};
private _key = "DCAC_slot_" + _slot;
private _prior = _session get "checkpoint";
private _generation = (_prior param [1, 0]) + 1;
private _snapshot = _state call DCAC_fnc_copyCampaignData;
{_snapshot deleteAt _x} forEach ["commander", "commandLease"];
private _record = [1, _generation, _mode, _snapshot];
private _records = [_record];
if (_prior isNotEqualTo []) then {_records pushBack _prior};
private _old = missionProfileNamespace getVariable [_key, []];
missionProfileNamespace setVariable [_key, _records];
if (!saveMissionProfileNamespace) exitWith {
    missionProfileNamespace setVariable [_key, _old];
    diag_log format ["[DCAC SAVE] %1 generation=%2 flush failed", _slot, _generation];
    false
};
if !(profileNamespace getVariable [_key, false]) then {
    profileNamespace setVariable [_key, true];
    saveProfileNamespace;
};
_session set ["checkpoint", _record];
_session set ["dirty", false];
diag_log format ["[DCAC SAVE] %1 generation=%2 t=%3 owner=%4 stock=%5 pending=%6",
    _slot, _generation, _state get "clock", ((_state get "locations") get "town") get "owner",
    ((_state get "locations") get "town") get "supply", _state get "pendingMoves"];
true
