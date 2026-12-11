// An off-map formation has an order status but no world position.
params ["_state", "_formation"];
private _sites = _state get "locations";
private _site = _sites get (_formation get "location");
private _order = (_state get "orders") getOrDefault [_formation get "activeOrder", createHashMap];
private _status = _order getOrDefault ["status", ""];
if !(_status in ["reserved", "pending", "driving"]) exitWith {
    [+(_site get "position"), format ["At %1", _site get "name"]]
};
private _destination = (_sites get (_order get "destination")) get "name";
switch _status do {
    case "reserved": {[+(_site get "position"), format ["Staging for %1", _destination]]};
    case "pending": {[[], format ["%1 in %2 s", _destination, ((_order get "arrival") - (_state get "clock")) max 0]]};
    default {[[], format ["Deploying to %1", _destination]]};
}
