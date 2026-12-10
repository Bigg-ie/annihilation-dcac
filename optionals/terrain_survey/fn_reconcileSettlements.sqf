// Apply reviewed corrections for Ivanivkova labels authored as villages.
params ["_sites", "_towns", "_terrain"];
if (toLower _terrain != "ivanivokova") exitWith {[_sites, _towns]};

private _installations = createHashMapFromArray [
    ["CfgWorlds/Ivanivokova/Names/Item50", "Plopka Base"],
    ["CfgWorlds/Ivanivokova/Names/Item51", "Military Storage Base"]
];
private _settlements = [];
{
    private _source = _x select 2 select 0 select 0;
    private _name = _x select 5 select 0;
    if ((_installations getOrDefault [_source, ""]) == _name) then {
        private _area = _x select 5 select 2;
        private _squareMeters = pi * (_area select 1) * (_area select 2);
        private _tier = ["minor", "major"] select (_squareMeters >= 100000);
        _sites pushBack ["military_installation", _x select 1, _x select 2, [], "", [_name, _area, _squareMeters, _tier]];
        continue;
    };
    if (_source == "CfgWorlds/Ivanivokova/Names/Item54" && {_name == "Metal Factory"}) then {continue};
    if (_source == "CfgWorlds/Ivanivokova/Names/Item53" && {_name == "Ivanivkova intl. Airport"}) then {
        private _position = _x select 1;
        private _evidence = _x select 2;
        private _airport = _sites findIf {
            (_x select 0) == "airfield" && {(_x select 1) distance2D _position <= 150}
        };
        if (_airport >= 0) then {
            (_sites select _airport select 2) append _evidence;
        } else {
            _sites pushBack ["airfield", _position, +_evidence, ["airfield"], ""];
        };
        continue;
    };
    _settlements pushBack _x;
} forEach _towns;
[_sites, _settlements]
