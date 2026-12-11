// Derive an estimated map position from the saved order and campaign clock.
params ["_state", "_formation"];
private _sites = _state get "locations";
private _site = _sites get (_formation get "location");
private _position = +(_site get "position");
private _order = (_state get "orders") getOrDefault [_formation get "activeOrder", createHashMap];
private _status = _order getOrDefault ["status", ""];
if !(_status in ["reserved", "pending"]) exitWith {[_position, format ["At %1", _site get "name"]]};
private _destination = _sites get (_order get "destination");
if (_status == "reserved") exitWith {[_position, format ["Staging for %1", _destination get "name"]]};
private _start = _order getOrDefault ["dispatched", _order get "issued"];
private _duration = (_order get "arrival") - _start;
private _fraction = ((((_state get "clock") - _start) / (_duration max 1)) max 0) min 1;
private _target = _destination get "position";
private _estimate = _position select [0, 2];
{
    _estimate set [_forEachIndex, _x + ((_target select _forEachIndex) - _x) * _fraction];
} forEach _estimate;
[_estimate, format ["En route to %1 (estimated)", _destination get "name"]]
