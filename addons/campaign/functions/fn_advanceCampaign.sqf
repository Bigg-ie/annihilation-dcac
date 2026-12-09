// Advance to an absolute campaign second. Return only newly completed order IDs.
params ["_state", ["_target", -1, [0]]];
if (_target <= (_state get "clock") || {floor _target != _target}) exitWith {[]};
private _orders = _state get "orders";
private _formations = _state get "formations";
private _queue = _state get "pendingMoves";
private _completed = [];
{
    private _order = _orders get _x;
    if ((_order get "arrival") > _target) exitWith {};
    private _formation = _formations get (_order get "formation");
    _formation set ["location", _order get "destination"];
    _formation set ["activeOrder", ""];
    _order set ["status", "completed"];
    _completed pushBack _x;
} forEach _queue;
if (_completed isNotEqualTo []) then {
    _state set ["pendingMoves", _queue select [count _completed, count _queue - count _completed]];
};
_state set ["clock", _target];
_completed
