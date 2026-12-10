// A model can label a review candidate. Campaign site IDs remain scenario-authored.
params ["_models"];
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
    ["ca\misc\fuel_tank_small.p3d", "fuel_depot"],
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
    ["jbad_structures\ind\ind_coltan_mine\jbad_ind_coltan_main.p3d", "mine"]
];
private _candidates = [];
private _unmatched = [];
private _paths = keys _models;
_paths sort true;
{
    private _path = _x;
    private _positions = +(_models get _path);
    _positions sort true;
    private _kind = _rules getOrDefault [_path, ""];
    if (_kind == "") then {
        _unmatched pushBack [_path, count _positions, _positions select 0];
    } else {
        {
            private _position = _x;
            private _index = _candidates findIf {
                (_x select 0) == _kind && {(_x select 1) distance2D _position <= 80}
            };
            if (_index < 0) then {
                _candidates pushBack [_kind, _position, [[_path, _position]]];
            } else {
                ((_candidates select _index) select 2) pushBack [_path, _position];
            };
        } forEach _positions;
    };
} forEach _paths;
[_candidates, _unmatched]
