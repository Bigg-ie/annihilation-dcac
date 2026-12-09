// Observers are [position, isAirVehicle]. Human occupancy includes dead players.
params ["_state", "_runtime", "_observers", "_occupied"];
if !("engagement" in _state) exitWith {};
private _engagement = _state get "engagement";
private _mode = _engagement get "mode";
if (_mode == "resolved") exitWith {};
private _center = _engagement get "center";
if (_mode == "virtual") exitWith {
    if (_occupied && {(_observers findIf {
        _x params ["_position", "_air"];
        _position distance2D _center <= ([500, 2000] select _air)
    }) >= 0}) then {[_state, _runtime] call DCAC_fnc_materializeEngagement};
};
private _remaining = [];
{
    if (alive _y) then {
        _remaining pushBackUnique (((_engagement get "roster") get _x) get "formation");
    };
} forEach (_runtime get "units");
if (count _remaining < 2) exitWith {[_state, _runtime, "resolved"] call DCAC_fnc_retireEngagement};
if (!_occupied) exitWith {[_state, _runtime, "empty"] call DCAC_fnc_retireEngagement};
if ((_observers findIf {
    _x params ["_position", "_air"];
    _position distance2D _center <= ([750, 3500] select _air)
}) >= 0) exitWith {_engagement deleteAt "retireAt"};
private _clock = _state get "clock";
if !("retireAt" in _engagement) then {_engagement set ["retireAt", _clock + 90]};
if (_clock >= (_engagement get "retireAt")) then {
    [_state, _runtime, "out of range"] call DCAC_fnc_retireEngagement;
};
