// Scenario coordinates, opening conditions and abstract transport links.
params ["_terrain", ["_catalog", false]];
private _sites = [];
private _routes = [];
private _districts = [];
private _points = createHashMap;
switch (_terrain) do {
    case "Altis": {
        private _gravia = ["town","Gravia","town","east",[14480,17660],80,["settlement"]];
        _sites = [
            ["west_depot","West depot","depot","west",[14200,16200],500,["general_storage"]],
            ["east_depot","East depot","depot","east",[15300,17700],500,["general_storage"]],
            _gravia
        ];
        _districts = [["athira","Athira",[13950,18700]], ["telos","Telos",[16250,17250]]];
        _points = createHashMapFromArray [["westRespawn",[14530,16780]],["aircraftParking",[14600,16780,0]]];
        if (_catalog) then {
            private _minorFuel = {
                params ["_position"];
                createHashMapFromArray [["fuelTier","minor"],["fuelPoint",_position]]
            };
            // Authored from the eight-stop Altis observer review. Gravia retains its prototype anchor.
            private _settlements = [
                ["town","Gravia",[14479.8,17614.3],[734.49,250],"town",450,[]],
                ["kavala","Kavala",[3458.95,12966.4],[500,200],"city",1200,[]],
                ["aggelochori","Aggelochori",[3687.78,13776.1],[400,100],"village",120,[]],
                ["zaros","Zaros",[9091.81,11961.9],[500,200],"town",450,[9205.86,12112.3]],
                ["lakka","Lakka",[12282,15732.3],[500,200],"town",450,[12026.5,15830.1]],
                ["pyrgos","Pyrgos",[16780.6,12604.5],[500,200],"city",1200,[16751,12513.2]]
            ];
            {
                _x params ["_id","_name","_position","_radii","_tier","_population","_fuel"];
                private _area = [_position, _radii select 0, _radii select 1, 0, false];
                private _profile = createHashMapFromArray [
                    ["area",_area], ["sizeTier",_tier], ["populationSeed",_population]
                ];
                private _capabilities = ["settlement"];
                if (_fuel isNotEqualTo []) then {
                    {_profile set [_x,_y]} forEach ([_fuel] call _minorFuel);
                    _capabilities pushBack "fuel_storage";
                };
                if (_id == "town") then {
                    _gravia pushBack _profile;
                } else {
                    _sites pushBack [_id,_name,"town","",_position,0,_capabilities,_profile];
                };
            } forEach _settlements;
            private _barracks = [[15297.2,17565.9]] call _minorFuel;
            _barracks set ["area",[[15278,17428],115,125,0,false]];
            _barracks set ["sizeTier","minor"];
            _sites append [
                ["west_mob","West staging base","mob","west",[14530,16780],0,["staging"]],
                ["east_fob","East staging base","fob","east",[15500,18200],0,["staging"]],
                ["fuel_depot","Airfield fuel depot","fuel_depot","west",[14750,16825],0,["fuel_storage"]],
                ["weapons_depot","West weapons depot","weapons_depot","west",[14320,16265],0,["weapons_storage"]],
                ["airport","Altis airfield","airfield","west",[14600,16780],0,["aviation","cargo_transfer"]],
                ["freight_entry","Air cargo entry","offmap_entry","west",[14610,16825],0,["imports"]],
                ["refinery","Fuel processing site","refinery","",[14900,17300],0,["fuel_processing"]],
                ["factory","Equipment works","factory","",[15100,17350],0,["equipment_production"]],
                ["mine","Mineral works","mine","",[15500,17850],0,["raw_material_source"]],
                ["farm","Gravia farm","farm","",[14650,17765],0,["food_source"]],
                ["kavala_fuel","Kavala north fuel station","fuel_depot","",[3757.27,13477.9],0,["fuel_storage"],
                    [[3757.27,13477.9]] call _minorFuel],
                ["airport_west_fuel","Airport west fuel station","fuel_depot","",[14173.3,16541.9],0,["fuel_storage"],
                    [[14173.3,16541.9]] call _minorFuel],
                ["airport_barracks","Altis Airport Barracks","military_installation","",[15278,17428],0,["fuel_storage"],_barracks]
            ];
            _routes = [
                ["air_entry","freight_entry","airport","transfer"],
                ["air_refinery","airport","refinery","road"],
                ["refinery_fuel","refinery","fuel_depot","road"],
                ["air_fuel","airport","fuel_depot","road"],
                ["mine_factory","mine","factory","road"],
                ["factory_west","factory","west_depot","road"],
                ["factory_east","factory","east_depot","road"],
                ["farm_gravia","farm","town","road"],
                ["west_lakka","west_depot","lakka","road"],
                ["lakka_zaros","lakka","zaros","road"],
                ["zaros_kavala","zaros","kavala","road"],
                ["zaros_pyrgos","zaros","pyrgos","road"],
                ["kavala_aggelochori","kavala","aggelochori","road"],
                ["aggelochori_fuel","aggelochori","kavala_fuel","road"],
                ["west_local_fuel","west_depot","airport_west_fuel","road"],
                ["barracks_gravia","airport_barracks","town","road"]
            ];
        };
    };
    case "Stratis": {
        _sites = [
            ["west_depot","Airfield warehouse","warehouse","west",[1940,5610],500,["general_storage"]],
            ["east_depot","Rogain warehouse","warehouse","east",[4900,5890],500,["general_storage"]],
            ["town","Agia Marina","town","east",[2940,5960],80,["settlement"]],
            ["west_mob","Airfield staging base","mob","west",[1960,5650],0,["staging"]],
            ["east_fob","Camp Rogain","fob","east",[4940,5890],0,["staging"]],
            ["airport","Stratis airfield","airfield","west",[1860,5550],0,["aviation","cargo_transfer"]],
            ["fuel_depot","Airfield fuel depot","fuel_depot","west",[1980,5600],0,["fuel_storage"]]
        ];
        _points = createHashMapFromArray [["westRespawn",[1960,5650]]];
        _routes = [
            ["air_supply","airport","west_depot","road"],
            ["air_fuel","airport","fuel_depot","road"],
            ["west_marina","west_depot","town","road"],
            ["east_marina","east_depot","town","road"]
        ];
    };
    default {throw format ["DCAC: unsupported terrain %1", _terrain]};
};
createHashMapFromArray [["sites",_sites],["routes",_routes],["districts",_districts],["points",_points]]
