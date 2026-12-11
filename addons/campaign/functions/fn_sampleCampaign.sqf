// A sample spanning an empty endpoint earns no campaign time.
params ["_state", "_session", "_runtime", "_now", "_elapsed", "_occupied", "_observers"];
private _wasOccupied = _session get "occupied";
_session set ["occupied", _occupied];
private _arrivals = [];
if (_occupied && {_wasOccupied} && {_elapsed > 0}) then {
    _arrivals = [_state, (_state get "clock") + _elapsed] call DCAC_fnc_tickFront;
};
if (_state get "engagementEnabled") then {
    [_state, _runtime, _observers, _occupied] call DCAC_fnc_updateEngagement;
};
_arrivals append ([_state, _runtime, false, _occupied] call DCAC_fnc_updateJTF);
if ((_session get "slot") == "") exitWith {_arrivals};
if (_occupied || {_wasOccupied}) then {_session set ["dirty", true]};
private _engagement = _state getOrDefault ["engagement", createHashMap];
if (_session get "dirty" && {(_engagement getOrDefault ["mode", ""]) != "live"} &&
    {_now >= (_session get "retryAt")} &&
    {!_occupied || {(_state get "clock") >= (_session get "checkpointAt")}}) then {
    [_state, _runtime, true, _occupied] call DCAC_fnc_updateJTF;
    if ([_state, _session] call DCAC_fnc_saveCampaignSlot) then {
        _session set ["checkpointAt", (_state get "clock") + 60];
    } else {
        _session set ["retryAt", _now + 10];
    };
};
_arrivals
