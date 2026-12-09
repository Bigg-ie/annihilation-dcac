// One transport allocation per side. Called at occupied review boundaries on the server.
params ["_state", "_side"];
private _services = _state getOrDefault ["theaterSupport", createHashMap];
if !(_side in _services) exitWith {};
private _office = _services get _side;
private _clock = _state get "clock";
private _depotId = _side + "_depot";
private _depot = (_state get "locations") get _depotId;
private _reserve = (_state get "formations") get (_side + "_reserve");
private _history = _office get "history";
private _trip = _office get "transit";
private _kinds = ["recovery", "replacement", "delivery", "relief"];

if (_trip isNotEqualTo []) then {
    _trip params ["_kind", "_amount", "_due"];
    if (_clock >= _due) then {
        switch (_kind) do {
            case 0;
            case 1: {_office set ["depotPersonnel", (_office get "depotPersonnel") + _amount]};
            case 2: {_depot set ["supply", (_depot get "supply") + _amount]};
            case 3: {_office set ["reliefDelivered", (_office get "reliefDelivered") + _amount]};
        };
        _history pushBack [_clock, "arrived", _kinds select _kind, _amount];
        _office set ["transit", []];
    };
};

// Personnel can join only an idle reserve physically at its own depot.
if ((_reserve get "location") == _depotId && {(_reserve get "activeOrder") == ""} && {!("engagement" in _reserve)}) then {
    private _transfer = (_office get "depotPersonnel") min ((32 - (_reserve get "personnel")) max 0);
    if (_transfer > 0) then {
        _reserve set ["personnel", (_reserve get "personnel") + _transfer];
        _office set ["depotPersonnel", (_office get "depotPersonnel") - _transfer];
        _history pushBack [_clock, "assigned", _side + "_reserve", _transfer];
    };
};

private _waiting = _office get "waiting";
private _inTransit = _office get "transit";
if (_inTransit isEqualTo [] && {(_waiting findIf {_x > 0}) < 0}) exitWith {
    _office set ["protectedStock", 0];
    _office set ["protectedFor", ""];
};
// Protect a local contingency stock while the profile's priority obligation is open.
// The goods remain in the depot and become discretionary again on receipt.
private _weights = _office get "weights";
private _priorityKind = _weights find (selectMax _weights);
private _beliefs = (_office get "reports") apply {[_x, _clock] call DCAC_fnc_supportBelief};
private _needed = _beliefs apply {(_x select 0) == "needed"};
private _protect = ((_waiting select _priorityKind) > 0 && {_needed select _priorityKind}) ||
    {(_inTransit param [0, -1]) == _priorityKind};
_office set ["protectedStock", [0, 20] select _protect];
_office set ["protectedFor", ["", _kinds select _priorityKind] select _protect];
if (_inTransit isNotEqualTo []) exitWith {};
private _stock = _depot get "supply";
private _personnel = _reserve get "personnel";
private _urgency = [0, 0, 0, 0];
if (_personnel < 16) then {_urgency set [1, 5]};
if (_stock < 40) then {_urgency set [2, 6]};
private _best = -1;
private _bestScore = -1;
private _alternatives = [];
{
    private _score = (_weights select _forEachIndex) + (_urgency select _forEachIndex);
    _alternatives pushBack [_kinds select _forEachIndex, _x, _weights select _forEachIndex, _urgency select _forEachIndex, _beliefs select _forEachIndex];
    if (_x > 0 && {_needed select _forEachIndex} && {_score > _bestScore}) then {
        _best = _forEachIndex;
        _bestScore = _score;
    };
} forEach _waiting;
if (_best < 0) exitWith {
    private _last = if (_history isEqualTo []) then {[]} else {_history select -1};
    if ((_last param [1, ""]) != "awaiting reports" || {(_last param [2, []]) isNotEqualTo _alternatives}) then {
        _history pushBack [_clock, "awaiting reports", _alternatives];
    };
};

private _amount = _waiting select _best;
_waiting set [_best, 0];
_office set ["transit", [_best, _amount, _clock + 30]];
_history pushBack [_clock, "dispatched", _kinds select _best, _amount, _bestScore, _stock, _personnel, _alternatives];
diag_log format ["[DCAC SUPPORT] side=%1 policy=%2 t=%3 job=%4 amount=%5 due=%6 score=%7",
    _side, _office get "policy", _clock, _kinds select _best, _amount, _clock + 30, _bestScore];
