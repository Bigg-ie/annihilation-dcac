// The caller has validated the order and holds its formation lock.
params ["_state", "_id"];
private _orders = _state get "orders";
private _arrival = (_orders get _id) get "arrival";
private _queue = _state get "pendingMoves";
private _index = _queue findIf {((_orders get _x) get "arrival") > _arrival};
if (_index < 0) then {
    _queue pushBack _id;
} else {
    _state set ["pendingMoves", (_queue select [0, _index]) + [_id] + (_queue select [_index, count _queue - _index])];
};
