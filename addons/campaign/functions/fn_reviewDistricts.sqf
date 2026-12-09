// Execute one side's district mandate after arrivals and support deliveries.
params ["_state", "_side"];
private _clock = _state get "clock";
private _office = (_state get "districtOffices") get _side;
private _credits = _office get "credits";
private _reports = _office get "reports";
private _orders = _state get "orders";
private _pending = _office get "order";
private _history = _office get "history";
if ((_office get "intent") == "complete") exitWith {};
{
    private _belief = [_reports get _x, _clock] call DCAC_fnc_supportBelief;
    if ((_belief select 0) == "unavailable") then {
        _credits deleteAt (_credits find _x);
        _history pushBack [_clock,"credit lost",_x,_belief];
    };
} forEach (+_credits);
if (_pending != "") then {
    private _order = _orders get _pending;
    if ((_order get "status") == "completed") then {
        private _district = _order get "destination";
        private _belief = [_reports get _district, _clock] call DCAC_fnc_supportBelief;
        if ((_belief select 0) == "available") then {_credits pushBackUnique _district};
        _history pushBack [_clock, "arrival", _pending, _district, _belief, +_credits];
        _office set ["order", ""];
    };
};
private _reserveId = _side + "_reserve";
private _reserve = (_state get "formations") get _reserveId;
if ((_office get "order") != "" || {(_reserve get "activeOrder") != ""} || {"engagement" in _reserve}) exitWith {};

private _depot = (_state get "locations") get (_side + "_depot");
private _support = (_state getOrDefault ["theaterSupport", createHashMap]) getOrDefault [_side, createHashMap];
private _policy = _support getOrDefault ["policy","neutral"];
private _funds = ((_depot get "supply") - (_support getOrDefault ["protectedStock", 0])) max 0;
private _quotes = createHashMapFromArray [["town",40],["athira",20],["telos",30]];
private _position = _reserve get "location";
private _previous = _office get "intent";
private _result = [_state get "districtPlans", _reports, _credits, _quotes, _funds, _clock, _policy,
    _office get "mandatePriority", _previous, _position] call DCAC_fnc_selectDistrictPlan;
_result params ["_intent", "_next", "_allowed", "_reason", "_alternatives"];
private _revision = _office get "revision";
private _changed = _intent != _previous || {_allowed isNotEqualTo (_office getOrDefault ["allowed", []])} ||
    {_next != (_office getOrDefault ["objective", ""])};
if (_changed) then {
    _revision = _revision + 1;
    _office set ["revision", _revision];
    _office set ["intent", _intent];
    _office set ["objective", _next];
    _office set ["allowed", _allowed];
    private _evidence = [];
    private _ids = keys _reports;
    _ids sort true;
    {_evidence pushBack [_x, [_reports get _x, _clock] call DCAC_fnc_supportBelief]} forEach _ids;
    _history pushBack [_clock,"intent",_revision,_policy,_intent,_next,_allowed,_reason,_funds,+_credits,_alternatives,_evidence];
    diag_log format ["[DCAC INTENT] side=%1 policy=%2 revision=%3 plan=%4 objective=%5 credits=%6",
        _side,_policy,_revision,_intent,_next,_credits];
};
if (_next == "" || {(_reserve get "personnel") < 16}) exitWith {};
if (_next == _position) exitWith {
    _credits pushBackUnique _next;
    _history pushBack [_clock,"local service",_revision,_next,+_credits];
};
private _sequence = (_office get "sequence") + 1;
private _id = format ["%1_district_%2", _side, _sequence];
if ([_state,_id,_reserveId,_next,_clock + 30] call DCAC_fnc_scheduleMove) then {
    private _record = _orders get _id;
    private _cost = _quotes get _next;
    _record set ["intent",_intent];
    _record set ["planRevision",_revision];
    _record set ["allowedSuccessors",+_allowed];
    _record set ["cost",_cost];
    _office set ["sequence",_sequence];
    _office set ["order",_id];
    _depot set ["supply",(_depot get "supply") - _cost];
    _history pushBack [_clock,"dispatch",_revision,_id,_next,_cost];
};
