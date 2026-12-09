// Build an independent, data-only fixture. The server owns the live instance.
params [["_campaignId", "", [""]]];
if (_campaignId isEqualTo "") exitWith {throw "DCAC: campaign ID is required"};

private _location = {
    params ["_name", "_kind", "_owner", "_position", "_stock"];
    createHashMapFromArray [
        ["name", _name], ["kind", _kind], ["owner", _owner],
        ["position", _position], ["supply", _stock]
    ]
};
private _formation = {
    params ["_sideId", "_depotId"];
    createHashMapFromArray [
        ["side", _sideId], ["location", _depotId],
        ["personnel", 32], ["activeOrder", ""]
    ]
};
private _locations = createHashMapFromArray [
    ["west_depot", ["West depot", "depot", "west", [14200, 16200], 500] call _location],
    ["east_depot", ["East depot", "depot", "east", [15300, 17700], 500] call _location],
    ["town", ["Gravia", "town", "east", [14480, 17660], 80] call _location]
];
private _formations = createHashMapFromArray [
    ["west_reserve", ["west", "west_depot"] call _formation],
    ["east_reserve", ["east", "east_depot"] call _formation]
];

createHashMapFromArray [
    ["schemaVersion", 1], ["id", _campaignId], ["terrain", "Altis"], ["clock", 0],
    ["factions", createHashMapFromArray [["west", "vanilla_nato"], ["east", "vanilla_csat"]]],
    ["locations", _locations], ["formations", _formations],
    ["reports", createHashMapFromArray [["west", []], ["east", []]]],
    ["orders", createHashMap], ["pendingMoves", []]
]
