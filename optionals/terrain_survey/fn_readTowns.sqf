// Seed settlements from named terrain locations and keep their config IDs as provenance.
private _names = configFile >> "CfgWorlds" >> worldName >> "Names";
private _tiers = createHashMapFromArray [
    ["namevillage", ["village", 120, 120]],
    ["namecity", ["town", 220, 450]],
    ["namecitycapital", ["city", 350, 1200]]
];
private _towns = [];
{
    private _tier = _tiers getOrDefault [toLower (getText (_x >> "type")), []];
    if (_tier isEqualTo []) then {continue};
    private _name = getText (_x >> "name");
    private _position = getArray (_x >> "position");
    if (_name == "" || {!(_position isEqualTypeParams [0,0])} ||
        {(_position findIf {_x <= 0 || {_x >= worldSize}}) >= 0}) then {continue};
    _tier params ["_size", "_defaultRadius", "_population"];
    private _radiusA = getNumber (_x >> "radiusA");
    private _radiusB = getNumber (_x >> "radiusB");
    if (_radiusA <= 0) then {_radiusA = _defaultRadius};
    if (_radiusB <= 0) then {_radiusB = _defaultRadius};
    private _area = [_position, _radiusA, _radiusB, getNumber (_x >> "angle"), false];
    private _source = format ["CfgWorlds/%1/Names/%2", worldName, configName _x];
    _towns pushBack ["town", _position, [[_source, _position]], [], "", [_name, _size, _area, _population, []]];
} forEach ("true" configClasses _names);
_towns
