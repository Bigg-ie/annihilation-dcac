// Build an independent, data-only fixture. The server owns the live instance.
params [["_campaignId", "", [""]], ["_terrain", "Altis"], ["_catalog", false]];
if (_campaignId isEqualTo "") exitWith {throw "DCAC: campaign ID is required"};

private _layout = [_terrain, _catalog] call DCAC_fnc_terrainLayout;
private _locations = createHashMap;
{
    _x params ["_id", "_name", "_kind", "_owner", "_position", "_supply", "_capabilities"];
    _locations set [_id, createHashMapFromArray [
        ["name", _name], ["kind", _kind], ["owner", _owner], ["position", _position],
        ["supply", _supply], ["capabilities", _capabilities]
    ]];
} forEach (_layout get "sites");

private _formation = {
    params ["_sideId", "_depotId"];
    createHashMapFromArray [
        ["side", _sideId], ["location", _depotId],
        ["personnel", 32], ["activeOrder", ""]
    ]
};
private _formations = createHashMapFromArray [
    ["west_reserve", ["west", "west_depot"] call _formation],
    ["east_reserve", ["east", "east_depot"] call _formation]
];

createHashMapFromArray [
    ["schemaVersion", 1], ["id", _campaignId], ["terrain", _terrain], ["clock", 0],
    ["factions", createHashMapFromArray [["west", "vanilla_nato"], ["east", "vanilla_csat"]]],
    ["siteCatalog", _catalog], ["routes", _layout get "routes"],
    ["locations", _locations], ["formations", _formations],
    ["reports", createHashMapFromArray [["west", []], ["east", []]]],
    ["orders", createHashMap], ["pendingMoves", []]
]
