// Read fixed-wing approaches authored in the loaded terrain configuration.
private _world = configFile >> "CfgWorlds" >> worldName;
private _airports = [_world] + ("true" configClasses (_world >> "SecondaryAirports"));
private _runways = [];
{
    private _position = getArray (_x >> "ilsPosition");
    private _direction = getArray (_x >> "ilsDirection");
    if (!(_position isEqualTypeParams [0,0]) || {!(_direction isEqualTypeParams [0,0,0])}) then {continue};
    _position params ["_east", "_north"];
    if (_east <= 0 || {_north <= 0} || {_east >= worldSize} || {_north >= worldSize} ||
        {abs (_direction select 0) + abs (_direction select 2) < 0.01}) then {continue};
    private _points = [_position];
    {
        for "_i" from 0 to (count _x - 2) step 2 do {
            private _point = _x select [_i, 2];
            if (_point isEqualTypeParams [0,0] &&
                {(_point findIf {_x <= 0 || {_x >= worldSize}}) < 0}) then {
                _points pushBackUnique _point;
            };
        };
    } forEach [getArray (_x >> "ilsTaxiIn"), getArray (_x >> "ilsTaxiOff")];
    private _path = format ["CfgWorlds/%1/ilsPosition", worldName];
    if (_forEachIndex > 0) then {
        _path = format ["CfgWorlds/%1/SecondaryAirports/%2/ilsPosition", worldName, configName _x];
    };
    _runways pushBack [_path, _position, _points, _direction];
} forEach _airports;
_runways
