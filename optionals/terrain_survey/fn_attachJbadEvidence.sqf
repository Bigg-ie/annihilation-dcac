// Attach structural context to an existing site without creating another POI.
params ["_sites", "_models", "_unmatched"];
private _mine = "jbad_structures\ind\ind_coltan_mine\";
private _fuel = "jbad_structures\ind\ind_fuelstation\";
private _civic = "jbad_structures\afghan_house_a\a_mosque_small\";
private _groups = [
    [_mine + "jbad_ind_coltan_main.p3d", 150, [
        _mine + "jbad_ind_coltan_conv1_10.p3d",
        _mine + "jbad_ind_coltan_conv1_end.p3d",
        _mine + "jbad_ind_coltan_conv1_main.p3d",
        _mine + "jbad_ind_coltan_conv2.p3d",
        _mine + "jbad_ind_coltan_hopper.p3d",
        _mine + "jbad_ind_coltan_main_part2.p3d",
        _mine + "jbad_ind_coltan_main_ruins.p3d"
    ]],
    [_fuel + "jbad_ind_fuelstation_feed.p3d", 35, [
        _fuel + "jbad_ind_fuelstation_build.p3d",
        _fuel + "jbad_ind_fuelstation_shed.p3d"
    ]],
    ["jbad_structures\ind\ind_sawmill\jbad_ind_sawmill.p3d", 100, [
        "jbad_structures\ind\ind_sawmill\jbad_ind_sawmillpen.p3d"
    ]],
    ["", 1e9, [
        _civic + "jbad_a_mosque_small_1.p3d",
        _civic + "jbad_a_mosque_small_2.p3d",
        "jbad_structures\mosque_big\jbad_mosque_big_hq.p3d",
        "jbad_structures\generalstore\jbad_a_generalstore_01.p3d",
        "jbad_structures\generalstore\jbad_a_generalstore_01a.p3d"
    ]]
];
{
    _x params ["_anchorModel", "_limit", "_paths"];
    private _placed = _paths select {_x in _models};
    if (_placed isEqualTo []) then {continue};
    private _anchors = [];
    {
        private _site = _x;
        if (_anchorModel == "") then {
            if ((_site select 0) == "town") then {
                _anchors pushBack [_site, _site select 1, _site select 5 select 2];
            };
        } else {
            {
                if ((_x select 0) == _anchorModel) then {
                    _anchors pushBack [_site, _x select 1, []];
                };
            } forEach (_site select 2);
        };
    } forEach _sites;
    if (_anchors isEqualTo []) then {continue};
    {
        private _model = _x;
        private _ordered = +(_models get _model);
        _ordered sort true;
        private _remaining = [];
        {
            private _point = _x;
            private _nearest = [];
            private _best = _limit;
            {
                _x params ["_site", "_anchor", "_area"];
                private _distance = _point distance2D _anchor;
                if (_distance < _best && {_area isEqualTo [] || {_point inArea _area}}) then {
                    _nearest = _site;
                    _best = _distance;
                };
            } forEach _anchors;
            if (_nearest isEqualTo []) then {
                _remaining pushBack _point;
            } else {
                (_nearest select 2) pushBack [_model, _point];
            };
        } forEach _ordered;
        private _index = _unmatched findIf {(_x select 0) == _model};
        if (_index < 0) then {continue};
        if (_remaining isEqualTo []) then {
            _unmatched deleteAt _index;
        } else {
            _unmatched set [_index, [_model, count _remaining, _remaining select 0]];
        };
    } forEach _placed;
} forEach _groups;
