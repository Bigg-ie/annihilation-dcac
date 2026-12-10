// A park is an area containing site candidates. It owns no separate stock.
params ["_sites"];
private _industrialKinds = ["industrial", "fuel_depot", "rail_station", "warehouse", "lumber_mill", "mine", "quarry", "oil_extraction"];
private _parks = [];
private _used = [];
{
    if ((_x select 0) != "industrial" || {_forEachIndex in _used}) then {continue};
    private _anchor = _x select 1;
    private _members = [];
    private _kinds = [];
    private _evidenceCount = 0;
    private _minX = _anchor select 0;
    private _maxX = _minX;
    private _minY = _anchor select 1;
    private _maxY = _minY;
    {
        _x params ["_kind", "_position", "_evidence"];
        if !(_kind in _industrialKinds && {!(_forEachIndex in _used)} &&
            {_anchor distance2D _position <= 325}) then {continue};
        _members pushBack _forEachIndex;
        _kinds pushBackUnique _kind;
        _evidenceCount = _evidenceCount + count _evidence;
        {
            (_x select 1) params ["_east", "_north"];
            _minX = _minX min _east;
            _maxX = _maxX max _east;
            _minY = _minY min _north;
            _maxY = _maxY max _north;
        } forEach _evidence;
    } forEach _sites;
    private _width = _maxX - _minX;
    private _height = _maxY - _minY;
    if (count _members >= 3 && {count _kinds >= 2} && {_evidenceCount >= 6} &&
        {(_width max _height) >= 180}) then {
        private _center = [(_minX + _maxX) / 2, (_minY + _maxY) / 2];
        private _halfSize = [(_width / 2) + 25, (_height / 2) + 25];
        _parks pushBack [_center, _halfSize, _members];
        _used append _members;
    };
} forEach _sites;
_parks
