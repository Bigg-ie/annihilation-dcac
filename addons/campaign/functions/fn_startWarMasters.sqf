// The opening brief is dated intelligence shared by the scenario designer.
params ["_state"];
if ("nextReview" in _state) exitWith {};
private _clock = _state get "clock";
private _owner = ((_state get "locations") get "town") get "owner";
{
    ((_state get "reports") get _x) pushBack [_clock, _owner, 12];
} forEach ["west", "east"];
_state set ["decisions", []];
_state set ["nextReview", _clock];
[_state, _clock] call DCAC_fnc_tickFront;
