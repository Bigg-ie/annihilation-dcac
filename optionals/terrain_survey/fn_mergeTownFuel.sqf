// Attach remaining minor depots after industrial parks and other facilities take their share.
params ["_sites", "_towns", "_terrain"];
if (_towns isEqualTo []) exitWith {_sites};
private _settlements = _towns apply {+_x};
{
    _x set [2, +(_x select 2)];
    _x set [3, +(_x select 3)];
    private _details = +(_x select 5);
    _details set [4, []];
    _x set [5, _details];
} forEach _settlements;
private _standalone = [];
{
    private _site = _x;
    if ((_site select 0) != "fuel_depot" || {(_site select 4) != "minor"}) then {
        _standalone pushBack _site;
        continue;
    };
    private _position = _x select 1;
    private _evidence = _x select 2;
    // Keep the airport barracks station clear of Gravia if its military evidence is missing.
    if (toLower _terrain == "altis" && {_position distance2D [15297.2,17565.9] <= 5}) then {
        _standalone pushBack _site;
        continue;
    };
    private _nearest = [];
    private _bestDistance = 1e9;
    {
        private _distance = _position distance2D (_x select 1);
        if (_distance >= _bestDistance) then {continue};
        (_x select 5 select 2) params ["_center", "_radiusA", "_radiusB", "_angle"];
        private _area = [_center, _radiusA + 125, _radiusB + 125, _angle, false];
        if ((_evidence findIf {!((_x select 1) inArea _area)}) < 0) then {
            _nearest = _x;
            _bestDistance = _distance;
        };
    } forEach _settlements;
    if (_nearest isEqualTo []) then {
        _standalone pushBack _site;
        continue;
    };
    (_nearest select 2) append _evidence;
    (_nearest select 3) pushBackUnique "fuel_depot";
    _nearest set [4, "minor"];
    (_nearest select 5 select 4) pushBack _position;
} forEach _sites;
_standalone + _settlements
