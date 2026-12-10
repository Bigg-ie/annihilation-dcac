private _state = DCAC_campaign;
private _session = DCAC_session;
private _terrain = worldName;
private _altis = toLower _terrain == "altis";
private _locations = _state get "locations";
private _routes = _state get "routes";
private _slot = _session get "slot";
private _check = {
    params ["_condition", "_reason"];
    if (!_condition) then {throw ("terrain adapter: " + _reason)};
};
[_state get "terrain" == _terrain && {_state get "id" == toLower _terrain + "_alpha" || {
    _state get "id" == toLower _terrain + "_bravo"
}}, "terrain-qualified slot ID"] call _check;
[(count _locations == ([7,21] select _altis)) && {count _routes == ([4,16] select _altis)}, "site and route counts"] call _check;
private _ids = [];
{
    _x params ["_id","_from","_to","_mode"];
    [_from in _locations && {_to in _locations} && {_from != _to} &&
        {!(_id in _ids)} && {_mode in ["road","transfer"]}, "route endpoints"] call _check;
    _ids pushBack _id;
} forEach _routes;
{
    [!(surfaceIsWater (_y get "position")), "site on land: " + _x] call _check;
    [markerPos ("dcac_" + _x) distance2D (_y get "position") < 1, "site marker: " + _x] call _check;
} forEach _locations;
private _respawn = markerPos "respawn_west";
[!surfaceIsWater _respawn && {_respawn distance2D ([[1960,5650],[14530,16780]] select _altis) < 1}, "respawn marker"] call _check;
private _deadline = diag_tickTime + 20;
waitUntil {uiSleep 0.1; (_session get "checkpoint") isNotEqualTo [] || {diag_tickTime >= _deadline}};
private _checkpoint = _session get "checkpoint";
[_checkpoint isNotEqualTo [], "initial checkpoint"] call _check;
private _site = _locations get "fuel_depot";
private _balance = _site get "supply";
private _generation = _checkpoint select 1;
if (_altis) then {
    {
        _x params ["_id","_tier","_seed","_fuelPoint"];
        private _location = _locations get _id;
        private _profile = _location get "profile";
        private _population = _seed;
        if (_id == "zaros" && {_slot == "altis_alpha"} && {_generation == 2}) then {_population = 449};
        [(_location get "kind") == "town" && {(_location get "population") == _population} &&
            {(_profile get "populationSeed") == _seed} && {(_profile get "sizeTier") == _tier} &&
            {_fuelPoint isEqualTo (_profile getOrDefault ["fuelPoint",[]])} &&
            {("fuel_storage" in (_location get "capabilities")) isEqualTo (_fuelPoint isNotEqualTo [])},
            "reviewed settlement: " + _id] call _check;
    } forEach [
        ["town","town",450,[]], ["kavala","city",1200,[]], ["aggelochori","village",120,[]],
        ["zaros","town",450,[9205.86,12112.3]], ["lakka","town",450,[12026.5,15830.1]],
        ["pyrgos","city",1200,[16751,12513.2]]
    ];
    private _barracks = _locations get "airport_barracks";
    [(_barracks get "kind") == "military_installation" &&
        {(_barracks get "profile" get "fuelPoint") isEqualTo [15297.2,17565.9]} &&
        {!("population" in _barracks)}, "airport barracks fuel sharing"] call _check;
    [(_locations get "kavala_fuel" get "profile" get "fuelTier") == "minor" &&
        {(_locations get "airport_west_fuel" get "profile" get "fuelTier") == "minor"},
        "standalone fuel stations retain their fuel tier"] call _check;
    diag_log "[DCAC TERRAIN] PASS: reviewed Altis settlements, embedded fuel and saved population";
};
if (_slot == toLower _terrain + "_bravo") exitWith {
    [_generation == 1 && {_balance == 0}, "Bravo retained its starting balance"] call _check;
    diag_log format ["[DCAC TERRAIN] PASS: %1 Bravo isolated", _terrain];
};
if (_generation == 1) exitWith {
    [_balance == 0, "Alpha starts empty"] call _check;
    private _saved = false;
    isNil {
        _site set ["supply",23];
        if (_altis) then {(_locations get "zaros") set ["population",449]};
        _saved = [_state,_session] call DCAC_fnc_saveCampaignSlot;
    };
    [_saved, "Alpha checkpoint flush"] call _check;
    diag_log format ["[DCAC TERRAIN] PASS: %1 Alpha saved 23", _terrain];
};
[_generation == 2 && {_balance == 23} && {_state get "clock" == 0}, "Alpha restart restored location state"] call _check;
diag_log format ["[DCAC TERRAIN] PASS: %1 Alpha restored 23", _terrain];
