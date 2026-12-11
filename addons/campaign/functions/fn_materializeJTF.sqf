// Use the roster config for the first arrival and the saved crew/vehicle state on restart.
params ["_spec", "_position", "_snapshot"];
_spec params ["_id", "_label", "_faction", "_team", "_hull", "_personnel"];
if (_snapshot isEqualTo []) exitWith {
    private _parking = _position findEmptyPosition [0, 80, _hull];
    if (_parking isEqualTo []) exitWith {[]};
    private _cfg = configFile >> "CfgGroups" >> "West" >> _faction >> "Mechanized" >> _team;
    if !(isClass _cfg) exitWith {[]};
    private _group = [_parking, west, _cfg] call BIS_fnc_spawnGroup;
    if (isNull _group) exitWith {[]};
    private _vehicles = [];
    {
        if (vehicle _x != _x) then {_vehicles pushBackUnique vehicle _x};
    } forEach units _group;
    if (count units _group != _personnel || {count _vehicles != 1} || {typeOf (_vehicles select 0) != _hull}) exitWith {
        {deleteVehicle _x} forEach units _group;
        {deleteVehicle _x} forEach _vehicles;
        deleteGroup _group;
        []
    };
    [_group, _vehicles]
};
_snapshot params ["_hulls", "_members"];
private _vehicles = [];
private _group = createGroup [west, true];
if (isNull _group) exitWith {[]};
private _failed = false;
{
    _x params ["_class", "_pos", "_dir", "_damage", "_fuel"];
    private _vehicle = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
    if (isNull _vehicle) exitWith {_failed = true};
    _vehicle setDir _dir;
    _vehicle setPosATL _pos;
    _vehicle setDamage _damage;
    _vehicle setFuel _fuel;
    _vehicles pushBack _vehicle;
} forEach _hulls;
if (!_failed) then {
    {
        _x params ["_class", "_pos", "_dir", "_damage", "_loadout", "_seat"];
        private _unit = _group createUnit [_class, _pos, [], 0, "CAN_COLLIDE"];
        if (isNull _unit) exitWith {_failed = true};
        _unit setDir _dir;
        _unit setPosATL _pos;
        _unit setUnitLoadout _loadout;
        _unit setDamage _damage;
        if (_seat isNotEqualTo []) then {
            _seat params ["_index", "_role", "_cargo", "_turret"];
            private _vehicle = _vehicles select _index;
            switch _role do {
                case "driver": {_unit moveInDriver _vehicle};
                case "cargo": {_unit moveInCargo [_vehicle, _cargo]};
                default {_unit moveInTurret [_vehicle, _turret]};
            };
            if (vehicle _unit != _vehicle) exitWith {_failed = true};
        };
        if (_failed) exitWith {};
    } forEach _members;
};
if (_failed) exitWith {
    {deleteVehicle _x} forEach units _group;
    {deleteVehicle _x} forEach _vehicles;
    deleteGroup _group;
    []
};
[_group, _vehicles]
