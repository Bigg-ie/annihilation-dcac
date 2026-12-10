// Scenario coordinates, opening conditions and abstract transport links.
params ["_terrain", ["_catalog", false]];
private _sites = [];
private _routes = [];
private _districts = [];
private _points = createHashMap;
switch (_terrain) do {
    case "Altis": {
        _sites = [
            ["west_depot","West depot","depot","west",[14200,16200],500,["general_storage"]],
            ["east_depot","East depot","depot","east",[15300,17700],500,["general_storage"]],
            ["town","Gravia","town","east",[14480,17660],80,["settlement"]]
        ];
        _districts = [["athira","Athira",[13950,18700]], ["telos","Telos",[16250,17250]]];
        _points = createHashMapFromArray [["westRespawn",[14530,16780]],["aircraftParking",[14600,16780,0]]];
        if (_catalog) then {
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
                ["farm","Gravia farm","farm","",[14650,17765],0,["food_source"]]
            ];
            _routes = [
                ["air_entry","freight_entry","airport","transfer"],
                ["air_refinery","airport","refinery","road"],
                ["refinery_fuel","refinery","fuel_depot","road"],
                ["air_fuel","airport","fuel_depot","road"],
                ["mine_factory","mine","factory","road"],
                ["factory_west","factory","west_depot","road"],
                ["factory_east","factory","east_depot","road"],
                ["farm_gravia","farm","town","road"]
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
