// Process arrivals before decisions at the same time, including across a skipped tick.
params ["_state", "_target"];
if !("nextReview" in _state) exitWith {[_state, _target] call DCAC_fnc_advanceCampaign};
if (_target < (_state get "clock") || {floor _target != _target}) exitWith {[]};
private _arrivals = [];
private _engagementEnabled = _state getOrDefault ["engagementEnabled", false];
private _next = _state get "nextReview";
while {_next <= _target} do {
    _arrivals append ([_state, _next] call DCAC_fnc_advanceCampaign);
    if (_engagementEnabled) then {[_state] call DCAC_fnc_advanceEngagement};
    if ("theaterSupport" in _state) then {
        {[_state, _x] call DCAC_fnc_reviewSupport} forEach ["west", "east"];
    };
    if ("districtOffices" in _state) then {
        {[_state, _x] call DCAC_fnc_reviewDistricts} forEach ["west", "east"];
    } else {
        if ((_state getOrDefault ["commander", -1]) == -1) then {
            [_state, "west", "east"] call DCAC_fnc_reviewSide;
        };
        [_state, "east", "west"] call DCAC_fnc_reviewSide;
    };
    _next = _next + 15;
    _state set ["nextReview", _next];
};
_arrivals append ([_state, _target] call DCAC_fnc_advanceCampaign);
if (_engagementEnabled) then {[_state] call DCAC_fnc_advanceEngagement};
_arrivals
