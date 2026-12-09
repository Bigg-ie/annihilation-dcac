// Opening theater accounts for the vanilla Altis scenario. Quantities are game units.
params ["_state", "_side", "_policy", "_inventory"];
private _policies = createHashMapFromArray [
    ["us_joint", [4, 1, 2, 1]], ["afrf", [1, 4, 2, 1]], ["pla", [2, 1, 4, 2]]
];
// Accounts in stable priority-tie order: isolated people, trained replacements,
// inbound joint cargo and relief cargo. Each finite opening lot moves only once.
private _inventories = createHashMapFromArray [
    ["us_joint", [4, 8, 60, 20]], ["afrf", [4, 16, 40, 20]], ["pla", [4, 8, 80, 20]]
];
if !(_side in ["west", "east"] && {_policy in _policies} && {_inventory in _inventories}) exitWith {false};
private _services = _state getOrDefault ["theaterSupport", createHashMap];
if (_side in _services) exitWith {
    private _current = _services get _side;
    (_current get "policy") == _policy && {(_current get "inventory") == _inventory}
};
private _lots = +(_inventories get _inventory);
private _office = createHashMapFromArray [
    ["version", 1], ["policy", _policy], ["inventory", _inventory], ["weights", +(_policies get _policy)],
    ["opening", +_lots], ["waiting", _lots], ["transit", []], ["depotPersonnel", 0],
    ["protectedStock", 0], ["protectedFor", ""],
    ["reports", [createHashMap, createHashMap, createHashMap, createHashMap]],
    ["reliefDelivered", 0], ["history", []]
];
_services set [_side, _office];
_state set ["theaterSupport", _services];
for "_kind" from 0 to 3 do {
    [_state, _side, _kind, "opening_manifest", _state get "clock", 3, "needed"] call DCAC_fnc_supportReport;
};
true
