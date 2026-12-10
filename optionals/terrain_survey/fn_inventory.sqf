// Collect placed structures and related terrain objects, indexed by their exact model paths.
private _models = createHashMap;
private _half = worldSize / 2;
private _objects = nearestTerrainObjects [
    [_half, _half], ["BUILDING", "HOUSE", "HOSPITAL", "FUELSTATION", "RUIN", "BUNKER", "QUAY", "RAILWAY"],
    _half * sqrt 2, false, true
];
{
    private _path = toLower ((getModelInfo _x) select 1);
    if (_path select [0,1] == "\") then {_path = _path select [1]};
    if (_path != "") then {
        private _positions = _models getOrDefault [_path, []];
        private _position = getPosWorld _x;
        _positions pushBack [_position select 0, _position select 1];
        _models set [_path, _positions];
    };
} forEach _objects;
_models
