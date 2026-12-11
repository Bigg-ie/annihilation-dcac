// Cache only terrain evidence. The server's mission override does not change the survey.
if !(isNil "DCAC_terrainClimateEvidence") exitWith {DCAC_terrainClimateEvidence};
private _key = "DCAC_terrainClimate_" + toLower worldName;
private _mods = getLoadedModsInfo apply {[_x select 1, _x select 5]};
private _fingerprint = [1, worldName, worldSize, productVersion select 3, _mods];
private _cacheable = isDedicated && {(_mods findIf {(_x select 1) == "" && {toLower (_x select 0) != "a3"}}) < 0};
private _saved = profileNamespace getVariable [_key, []];
private _cached = _cacheable && {_saved isEqualTypeParams [[], "", createHashMap, 0]} &&
    {(_saved select 0) isEqualTo _fingerprint};
private _counts = createHashMap;
private _land = 0;
private _climate = "";
if (_cached) then {
    _saved params ["", "_savedClimate", "_savedCounts", "_savedLand"];
    _climate = _savedClimate;
    _counts = _savedCounts;
    _land = _savedLand;
} else {
    private _columns = 24;
    private _step = worldSize / _columns;
    private _radius = 120 min (_step * 0.20);
    private _layerMask = [0, true] select ((productVersion select 2) >= 218);
    private _surfaceCounts = createHashMap;
    private _surfaceChars = createHashMap;
    for "_col" from 0 to (_columns - 1) do {
        for "_row" from 0 to (_columns - 1) do {
            private _pos = [(_col + 0.5) * _step, (_row + 0.5) * _step];
            if (surfaceIsWater _pos) then {continue};
            _land = _land + 1;
            private _surface = surfaceType (_pos + [_layerMask]);
            _surfaceCounts set [_surface, 1 + (_surfaceCounts getOrDefault [_surface, 0])];
            private _clutter = _surfaceChars getOrDefault [_surface, ""];
            if !(_surface in _surfaceChars) then {
                private _id = _surface;
                if (_id select [0, 1] == "#") then {_id = _id select [1]};
                _clutter = getText (configFile >> "CfgSurfaces" >> _id >> "character");
                _surfaceChars set [_surface, _clutter];
            };
            private _models = [];
            // A snow-covered cell is already diagnostic. Search only a small area for vegetation elsewhere.
            if (([_surface, [], _clutter] call DCAC_fnc_climateSample) != "arctic") then {
                {
                    _models pushBackUnique ((getModelInfo _x) select 1);
                } forEach ((nearestTerrainObjects [_pos, ["TREE", "SMALL TREE"], _radius, false, true]) select [0, 8]);
            };
            private _sample = [_surface, _models, _clutter] call DCAC_fnc_climateSample;
            if (_sample != "") then {_counts set [_sample, 1 + (_counts getOrDefault [_sample, 0])]};
        };
    };
    _climate = [_counts, _land] call DCAC_fnc_climateVote;
    private _rankedSurfaces = (keys _surfaceCounts) apply {[_surfaceCounts get _x, _x]};
    _rankedSurfaces sort false;
    diag_log format ["[DCAC CLIMATE] terrain=%1 sampled surfaces=%2", worldName, _rankedSurfaces select [0, 8]];
    if (_cacheable) then {
        profileNamespace setVariable [_key, [_fingerprint, _climate, _counts, _land]];
        saveProfileNamespace;
    };
};
private _source = ["scan", "cache"] select _cached;
diag_log format ["[DCAC CLIMATE] terrain=%1 source=%2 climate=%3 land=%4 votes=%5",
    worldName, _source, ["undetermined", _climate] select (_climate != ""), _land,
    ["arid", "temperate", "tropical", "arctic"] apply {_counts getOrDefault [_x, 0]}];
DCAC_terrainClimateEvidence = [_climate, _source, _counts, _land];
DCAC_terrainClimateEvidence
