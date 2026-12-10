// An installation can claim facilities within its footprint or at a reviewed service point.
params ["_sites", "_terrain"];
private _installations = _sites select {(_x select 0) == "military_installation"};
if (_installations isEqualTo []) exitWith {_sites};
private _reviewedFuel = [15297.2,17565.9];
private _airportBarracks = [];
if (toLower _terrain == "altis") then {
    _airportBarracks = (_installations select {(_x select 5 select 0) == "Altis Airport Barracks"}) param [0, []];
};
private _remaining = [];
{
    private _fuel = _x;
    if ((_fuel select 0) != "fuel_depot") then {
        _remaining pushBack _fuel;
        continue;
    };
    private _position = _fuel select 1;
    private _evidence = _fuel select 2;
    private _tier = _fuel select 4;
    private _installation = [];
    if (_airportBarracks isNotEqualTo [] && {_position distance2D _reviewedFuel <= 5} &&
        {(_evidence findIf {(_x select 1) distance2D _reviewedFuel > 25}) < 0}) then {
        _installation = _airportBarracks;
    } else {
        private _nearest = 1e9;
        {
            private _distance = _position distance2D (_x select 1);
            private _area = _x select 5 select 1;
            if (_distance < _nearest && {(_evidence findIf {!((_x select 1) inArea _area)}) < 0}) then {
                _installation = _x;
                _nearest = _distance;
            };
        } forEach _installations;
    };
    if (_installation isEqualTo []) then {
        _remaining pushBack _fuel;
        continue;
    };
    (_installation select 2) append _evidence;
    (_installation select 3) pushBackUnique "fuel_depot";
    if (_tier == "major" || {(_installation select 4) == ""}) then {_installation set [4, _tier]};
    (_installation select 5 select 4) pushBack [_position, _tier];
} forEach _sites;
_remaining
