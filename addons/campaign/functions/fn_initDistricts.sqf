// Scenario-owned district service exercise. Each side has separate evidence and credits.
params ["_state"];
if ("districtPlans" in _state) exitWith {};
private _locations = _state get "locations";
{
    _x params ["_id", "_name", "_position"];
    _locations set [_id, createHashMapFromArray [
        ["name", _name], ["kind", "town"], ["owner", ""], ["position", _position], ["supply", 0]
    ]];
} forEach [["athira","Athira",[13950,18700]], ["telos","Telos",[16250,17250]]];

// Each plan needs its first district and one of its successors. Stable IDs break ties.
_state set ["districtPlans", [
    ["alternatives", "athira", ["telos","town"], false],
    ["continuity", "town", ["telos"], false],
    ["shared", "town", ["athira"], true]
]];
private _offices = createHashMap;
{
    private _reports = createHashMap;
    {
        _reports set [_x, createHashMapFromArray [["opening", [_state get "clock", 3, "available", _state get "clock"]]]];
    } forEach ["town","athira","telos"];
    _offices set [_x, createHashMapFromArray [
        ["reports", _reports], ["credits", []], ["intent", ""], ["revision", 0],
        ["order", ""], ["sequence", 0], ["mandatePriority", "town"], ["history", []]
    ]];
} forEach ["west","east"];
_state set ["districtOffices", _offices];
