// Use a stable order ID and absolute arrival time. An identical retry is safe.
// Run mutations on the server from a single unscheduled call.
params ["_state", ["_id", "", [""]], ["_formationId", "", [""]],
    ["_destination", "", [""]], ["_arrival", -1, [0]]];
if (_id isEqualTo "") exitWith {false};

private _orders = _state get "orders";
if (_id in _orders) exitWith {
    private _existing = _orders get _id;
    (_existing get "formation") isEqualTo _formationId &&
    {(_existing get "destination") isEqualTo _destination} &&
    {(_existing get "arrival") isEqualTo _arrival}
};

private _formations = _state get "formations";
if (!(_formationId in _formations) || {!(_destination in (_state get "locations"))}) exitWith {false};
private _formation = _formations get _formationId;
if ((_formation get "activeOrder") isNotEqualTo "" ||
    {(_formation get "location") isEqualTo _destination} ||
    {_arrival <= (_state get "clock")} || {floor _arrival != _arrival}) exitWith {false};

private _order = createHashMapFromArray [
    ["formation", _formationId], ["destination", _destination],
    ["issued", _state get "clock"], ["arrival", _arrival], ["status", "pending"]
];
private _queue = _state get "pendingMoves";
// Retain issue order when two formations arrive in the same campaign second.
private _index = _queue findIf {((_orders get _x) get "arrival") > _arrival};
if (_index < 0) then {
    _queue pushBack _id;
} else {
    _state set ["pendingMoves", (_queue select [0, _index]) + [_id] + (_queue select [_index, count _queue - _index])];
};
_orders set [_id, _order];
_formation set ["activeOrder", _id];
true
