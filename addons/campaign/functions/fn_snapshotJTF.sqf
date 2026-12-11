// Persist data only. The object handles stay in the mission runtime.
params ["_group", "_vehicles"];
private _hulls = _vehicles select {alive _x};
private _seats = [];
{
    private _index = _forEachIndex;
    {
        _x params ["_unit", "_role", "_cargo", "_turret"];
        _seats pushBack [_unit, [_index, _role, _cargo, _turret]];
    } forEach (fullCrew _x);
} forEach _hulls;
[
    _hulls apply {[typeOf _x, getPosATL _x, getDir _x, damage _x, fuel _x]},
    ((units _group) select {alive _x}) apply {
        private _member = _x;
        private _seatIndex = _seats findIf {(_x select 0) isEqualTo _member};
        private _seat = if (_seatIndex < 0) then {[]} else {(_seats select _seatIndex) select 1};
        [typeOf _member, getPosATL _member, getDir _member, damage _member, getUnitLoadout _member, _seat]
    }
]
