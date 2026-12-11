// This server addon is optional. The survey never replaces an authored campaign catalog.
if (!isDedicated || {missionName == ""} || {worldSize <= 0}) exitWith {};
[] spawn {
    private _started = diag_tickTime;
    if !(isNil "DCAC_fnc_scanTerrainClimate") then {isNil {call DCAC_fnc_scanTerrainClimate}};
    private _key = "DCAC_terrainSurvey_" + toLower worldName;
    // Use the engine build and loaded mod hashes as a conservative cache fingerprint.
    private _mods = getLoadedModsInfo apply {[_x select 1, _x select 5]};
    private _fingerprint = [1, worldName, worldSize, productVersion select 3, _mods];
    private _record = profileNamespace getVariable [_key, []];
    private _cacheable = (_mods findIf {(_x select 1) == "" && {toLower (_x select 0) != "a3"}}) < 0;
    private _cached = _cacheable && {_record isEqualTypeParams [[], createHashMap]} &&
        {(_record select 0) isEqualTo _fingerprint} && {count (_record select 1) > 0};
    private _models = if (_cached) then {_record select 1} else {call DCAC_Survey_fnc_inventory};
    private _runways = call DCAC_Survey_fnc_readRunways;
    private _towns = call DCAC_Survey_fnc_readTowns;
    if (count _models == 0 && {_runways isEqualTo []} && {_towns isEqualTo []}) exitWith {
        diag_log format ["[DCAC SURVEY] FAIL: no structures, configured runways or settlements on %1", worldName];
    };
    if (_cacheable && {!_cached}) then {
        profileNamespace setVariable [_key, [_fingerprint, _models]];
        saveProfileNamespace;
    };
    private _result = [_models, worldName, [], _runways, _towns] call DCAC_Survey_fnc_classify;
    _result params ["_candidates", "_unmatched"];
    {diag_log format ["[DCAC SURVEY] candidate %1", _x]} forEach _candidates;
    {diag_log format ["[DCAC SURVEY] unmatched %1", _x]} forEach _unmatched;
    private _parks = {(_x select 0) == "industrial_park"} count _candidates;
    private _settlements = _candidates select {(_x select 0) == "town"};
    private _townFuel = {"fuel_depot" in (_x select 3)} count _settlements;
    private _source = if (_cached) then {"cache"} else {["uncached scan","scan"] select _cacheable};
    DCAC_terrainSurvey = [_source, _models, _result];
    diag_log format ["[DCAC SURVEY] ready terrain=%1 source=%2 models=%3 candidates=%4 unmatched=%5 seconds=%6 parks=%7 runways=%8 towns=%9 townFuel=%10",
        worldName, _source, count _models, count _candidates, count _unmatched, diag_tickTime - _started, _parks, count _runways, count _settlements, _townFuel];
};
