// Terrain evidence labels review candidates. Campaign site IDs remain scenario-authored.
params ["_models", ["_terrain", worldName], ["_majorFuelPositions", []], ["_runways", []], ["_towns", []]];
private _rules = createHashMapFromArray [
    ["a3\structures_f\ind\airport\airport_tower_f.p3d", "airfield"],
    ["a3\structures_f\ind\airport\airport_center_f.p3d", "airfield"],
    ["a3\structures_f_exp\infrastructure\airports\airport_01_controltower_f.p3d", "airfield"],
    ["a3\structures_f_exp\infrastructure\airports\airport_01_terminal_f.p3d", "airfield"],
    ["a3\structures_f_exp\infrastructure\airports\airport_02_terminal_f.p3d", "airfield"],
    ["a3\structures_f\dominants\hospital\hospital_f.p3d", "hospital"],
    ["a3\structures_f\dominants\hospital\hospital_main_f.p3d", "hospital"],
    ["a3\structures_f\ind\factory\factory_main_f.p3d", "industrial"],
    ["a3\structures_f_enoch\industrial\houses\factory_02_f.p3d", "industrial"],
    ["a3\structures_f_enoch\industrial\mines\mine_01_warehouse_f.p3d", "mine"],
    ["a3\structures_f_exp\industrial\surfacemine_01\sm_01_shed_f.p3d", "mine"],
    ["a3\structures_f_enoch\industrial\sawmills\sawmill_01_f.p3d", "lumber_mill"],
    ["a3\structures_f_enoch\infrastructure\railways\rail_station_big_f.p3d", "rail_station"],
    ["a3\structures_f_exp\industrial\port\warehouse_01_f.p3d", "warehouse"],
    ["a3\structures_f_exp\industrial\port\warehouse_02_f.p3d", "warehouse"],
    ["ca\buildings\ammostore2.p3d", "weapons_depot"],
    ["ca\misc\fuel_tank_big.p3d", "fuel_depot"],
    ["a3\structures_f\ind\fuelstation_small\fs_feed_f.p3d", "fuel_depot"],
    ["ca\structures\house\church_05r\church_05r.p3d", "civic_landmark"],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_01.p3d", "industrial"],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_02.p3d", "industrial"],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_03.p3d", "industrial"],
    ["ca\buildings2\ind_cementworks\ind_mlyn\ind_mlyn_04.p3d", "industrial"],
    ["ca\signs\nemocnice.p3d", "hospital"],
    ["ca\structures\house\a_hospital\a_hospital.p3d", "hospital"],
    ["ca\structures\ind_quarry\ind_quarry.p3d", "quarry"],
    ["ca\structures\ind_sawmill\ind_sawmill.p3d", "lumber_mill"],
    ["ca\structures\rail\rail_station_big\rail_station_big.p3d", "rail_station"],
    ["ca\structures_e\ind\ind_coltan_mine\ind_coltan_main_ep1.p3d", "mine"],
    ["ca\structures_e\ind\ind_oil_mine\ind_oil_pump_ep1.p3d", "oil_extraction"],
    ["ca\structures_e\ind\ind_oil_mine\ind_oil_tower_ep1.p3d", "oil_extraction"],
    ["dbe1\models_dbe1\pila\pila.p3d", "lumber_mill"],
    ["cup\terrains\cup_terrains_opx_structures_complex\infrastructure\clinic\cup_opx_clinic.p3d", "hospital"],
    ["rhsterracore\addons\rhs_structures_a2_port\industrial\ind_oil\bis_ind_oil_pump_02.p3d", "oil_extraction"],
    ["rhsterracore\addons\rhs_structures_a2_port\industrial\ind_oil\bis_ind_oil_tower_02.p3d", "oil_extraction"],
    ["rhsterracore\addons\rhs_structures_public_2\hospital\rhs_hospital_fw.p3d", "hospital"],
    ["rhsterracore\addons\rhs_structures_public_2\hospital\rhs_hospital_lw.p3d", "hospital"],
    ["rhsterracore\addons\rhs_structures_public_2\hospital\rhs_hospital_rw.p3d", "hospital"],
    ["jbad_structures\ind\ind_coltan_mine\jbad_ind_coltan_main.p3d", "mine"],
    ["jbad_structures\ind\ind_fuelstation\jbad_ind_fuelstation_feed.p3d", "fuel_depot"],
    ["jbad_structures\ind\ind_oil_mine\jbad_ind_oil_pump.p3d", "oil_extraction"],
    ["jbad_structures\ind\ind_sawmill\jbad_ind_sawmill.p3d", "lumber_mill"]
];
private _worldRules = if (toLower _terrain == "chernarus") then {
    createHashMapFromArray [["ca\structures\ind_quarry\ind_quarry.p3d", [[12904.23,6267.40], "industrial"]]]
} else {
    createHashMap
};
// Rejected in the second Chernarus observer audit. Keep the evidence in the report.
private _rejectedTanks = if (toLower _terrain == "chernarus") then {
    [[6656.30,2677.52], [13003.02,6287.82]]
} else {
    []
};
private _unmatched = [];
private _byKind = createHashMap;
private _installations = [_models, _terrain] call DCAC_Survey_fnc_findInstallations;
private _claimedMilitaryModels = createHashMap;
{
    {
        _x params ["_model", "_position"];
        private _claimed = _claimedMilitaryModels getOrDefault [_model, []];
        _claimed pushBack _position;
        _claimedMilitaryModels set [_model, _claimed];
    } forEach (_x select 2);
} forEach _installations;
private _sites = _runways apply {
    _x params ["_path", "_position", "_points", "_direction"];
    ["airfield", _position, [[_path, _position]], ["airfield"], "", [_points, _direction]]
};
// These CUP and JBAD structures can also occur in military compounds. They corroborate
// a configured approach but cannot create an airfield on their own.
private _airfieldSupportModels = [
    "ca\buildings\hangar_2.p3d",
    "ca\buildings\ss_hangar.p3d",
    "ca\structures\mil\mil_controltower.p3d",
    "ca\structures_e\mil\mil_controltower_ep1.p3d",
    "ca\structures_e\mil\mil_hangar_ep1.p3d",
    "jbad_structures\ind\hangar_2\jbad_hangar_2.p3d",
    "jbad_structures\mil\jbad_mil_controltower.p3d"
];
{
    private _path = _x;
    private _positions = _y;
    if (_path in _claimedMilitaryModels) then {_positions = _positions - (_claimedMilitaryModels get _path)};
    if (_path == "ca\misc\fuel_tank_big.p3d" && {_rejectedTanks isNotEqualTo []}) then {
        private _rejected = _positions select {
            private _position = _x;
            (_rejectedTanks findIf {_x distance2D _position <= 8}) >= 0
        };
        if (_rejected isNotEqualTo []) then {
            _rejected sort true;
            _unmatched pushBack [_path, count _rejected, _rejected select 0, "visual exclusion"];
            _positions = _positions - _rejected;
        };
    };
    if (_positions isEqualTo []) then {continue};
    private _kind = _rules getOrDefault [_path, ""];
    if (_runways isNotEqualTo [] && {_kind == "airfield" || {_path in _airfieldSupportModels}}) then {
        // Distinctive airport buildings can sit across aprons or parallel runways.
        private _radius = [350,650] select (_kind == "airfield");
        _positions = +_positions;
        _positions sort true;
        _positions = _positions select {
            private _position = _x;
            private _nearest = -1;
            private _limit = _radius;
            {
                private _runwayIndex = _forEachIndex;
                {
                    private _distance = _position distance2D _x;
                    if (_distance < _limit) then {
                        _limit = _distance;
                        _nearest = _runwayIndex;
                    };
                } forEach (_x select 2);
            } forEach _runways;
            if (_nearest < 0) then {true} else {
                (_sites select _nearest select 2) pushBack [_path, _position];
                false
            }
        };
    };
    if (_positions isEqualTo []) then {continue};
    if (_kind == "") then {
        private _ordered = +_positions;
        _ordered sort true;
        _unmatched pushBack [_path, count _ordered, _ordered select 0];
    } else {
        private _override = _worldRules getOrDefault [_path, []];
        {
            private _siteKind = _kind;
            if (_override isNotEqualTo [] && {_x distance2D (_override select 0) <= 25}) then {
                _siteKind = _override select 1;
            };
            private _objects = _byKind getOrDefault [_siteKind, []];
            _objects pushBack [_x select 0, _x select 1, _path];
            _byKind set [_siteKind, _objects];
        } forEach _positions;
    };
} forEach _models;
_unmatched sort true;
{(_x select 2) sort true} forEach _sites;

// Link distances are provisional game-map survey settings in meters.
private _linkDistances = createHashMapFromArray [
    ["airfield", 250],
    ["fuel_depot", 125],
    ["industrial", 180],
    ["lumber_mill", 140],
    ["mine", 250],
    ["oil_extraction", 350],
    ["quarry", 250],
    ["rail_station", 120],
    ["warehouse", 120]
];
private _kinds = keys _byKind;
_kinds sort true;
{
    private _kind = _x;
    private _remaining = _byKind get _kind;
    _remaining sort true;
    private _linkDistance = _linkDistances getOrDefault [_kind, 80];
    while {_remaining isNotEqualTo []} do {
        private _group = [_remaining deleteAt 0];
        // Each object in the group can connect another object of the same type.
        private _i = 0;
        while {_i < count _group && {_remaining isNotEqualTo []}} do {
            private _center = _group select _i;
            _remaining = _remaining select {
                if ((_center select [0,2]) distance2D (_x select [0,2]) > _linkDistance) then {true} else {
                    _group pushBack _x;
                    false
                }
            };
            _i = _i + 1;
        };
        private _evidence = _group apply {[_x select 2, [_x select 0, _x select 1]]};
        private _centroid = [0, 0];
        {
            _centroid set [0, (_centroid select 0) + (_x select 0)];
            _centroid set [1, (_centroid select 1) + (_x select 1)];
        } forEach _group;
        _centroid = _centroid vectorMultiply (1 / count _group);
        private _near = _group apply {[(_x select [0,2]) distance2D _centroid, _x select 0, _x select 1]};
        _near sort true;
        private _capabilities = [[], [_kind]] select (_kind != "civic_landmark");
        _sites pushBack [_kind, (_near select 0) select [1,2], _evidence, _capabilities];
    };
} forEach _kinds;

// Add compatible ancillary sites to their nearest primary site. Use the primary's
// own structures for the distance so an attached warehouse cannot bridge two sites.
private _supportRules = createHashMapFromArray [
    ["fuel_depot", [["oil_extraction", 175], ["airfield", 125]]],
    ["warehouse", [["industrial", 125], ["lumber_mill", 125], ["mine", 125], ["quarry", 125], ["oil_extraction", 125], ["rail_station", 125], ["airfield", 125]]],
    ["weapons_depot", [["airfield", 125]]]
];
private _attached = [];
{
    private _support = _x;
    private _kind = _support select 0;
    if !(_kind in _supportRules) then {continue};
    private _members = _support select 2;
    private _best = -1;
    private _bestDistance = 1e9;
    {
        _x params ["_primaryKind", "_limit"];
        {
            private _primary = _x;
            private _primaryIndex = _forEachIndex;
            if ((_primary select 0) != _primaryKind) then {continue};
            {
                _x params ["_model", "_point"];
                if ((_rules getOrDefault [_model, ""]) != _primaryKind) then {continue};
                {
                    private _distance = _point distance2D (_x select 1);
                    if (_distance <= _limit && {_distance < _bestDistance}) then {
                        _best = _primaryIndex;
                        _bestDistance = _distance;
                    };
                } forEach _members;
            } forEach (_primary select 2);
        } forEach _sites;
    } forEach (_supportRules get _kind);
    if (_best >= 0) then {
        private _primary = _sites select _best;
        (_primary select 2) append _members;
        (_primary select 3) pushBackUnique _kind;
        _attached pushBack _forEachIndex;
    };
} forEach _sites;
private _candidates = [];
{
    if !(_forEachIndex in _attached) then {_candidates pushBack _x};
} forEach _sites;
// Recognized fuel storage starts at the local tier. Major requires both an
// authored approval and evidence of a nearby industrial or oil-production site.
{
    private _site = _x;
    private _tier = "";
    if ("fuel_depot" in (_site select 3)) then {
        _tier = "minor";
        private _position = _site select 1;
        if ((_majorFuelPositions findIf {_x distance2D _position <= 25}) >= 0 &&
            {(_candidates findIf {(_x select 0) in ["industrial","oil_extraction"] &&
                {(_x select 1) distance2D _position <= 325}}) >= 0}) then {
            _tier = "major";
        };
    };
    _site set [4, _tier];
} forEach _candidates;
private _industry = [_candidates] call DCAC_Survey_fnc_findIndustrialParks;
private _reviewed = [_industry + _installations, _towns, _terrain] call DCAC_Survey_fnc_reconcileSettlements;
_reviewed set [0, [_reviewed select 0, _terrain] call DCAC_Survey_fnc_mergeInstallationFuel];
private _finalSites = (_reviewed + [_terrain]) call DCAC_Survey_fnc_mergeTownFuel;
[_finalSites, _models, _unmatched] call DCAC_Survey_fnc_attachJbadEvidence;
[_finalSites, _unmatched]
