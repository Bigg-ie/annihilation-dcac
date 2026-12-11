// Use a stable order ID and absolute arrival time. An identical retry is safe.
// Run mutations on the server from a single unscheduled call.
params ["_state", ["_id", "", [""]], ["_formationId", "", [""]],
    ["_destination", "", [""]], ["_arrival", -1, [0]], ["_live", false, [false]]];
if (_id isEqualTo "") exitWith {false};

private _orders = _state get "orders";
if (_id in _orders) exitWith {
    private _existing = _orders get _id;
    (_existing get "formation") isEqualTo _formationId &&
    {(_existing get "destination") isEqualTo _destination} &&
    {(_existing getOrDefault ["live", false]) isEqualTo _live} &&
    {_live || {(_existing getOrDefault ["arrival", -1]) isEqualTo _arrival}} &&
    {(_existing get "status") in ["pending","driving","completed"]}
};

private _formations = _state get "formations";
if (!(_formationId in _formations) || {!(_destination in (_state get "locations"))}) exitWith {false};
private _formation = _formations get _formationId;
if (("engagement" in _formation) || {(_formation get "activeOrder") isNotEqualTo ""} ||
    {(_formation get "location") isEqualTo _destination} ||
    {_arrival <= (_state get "clock")} || {floor _arrival != _arrival}) exitWith {false};

private _order = createHashMapFromArray [
    ["formation", _formationId], ["destination", _destination],
    ["issued", _state get "clock"], ["status", ["pending", "driving"] select _live]
];
_orders set [_id, _order];
_formation set ["activeOrder", _id];
if (_live) then {
    _order set ["live", true];
} else {
    _order set ["arrival", _arrival];
    [_state, _id] call DCAC_fnc_queueArrival;
};
true
