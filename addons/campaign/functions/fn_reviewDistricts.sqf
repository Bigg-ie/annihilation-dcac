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
        _pending = "";
    };
};
private _reserveId = _side + "_reserve";
private _reserve = (_state get "formations") get _reserveId;
if ((_reserve get "activeOrder") != _pending) exitWith {};
// A lease transfers new decisions. Keep accounting for previously accepted work.
if (_side == "west" && {(_state getOrDefault ["commander",-1]) != -1}) exitWith {
    if (_pending != "") then {
        private _order = _orders get _pending;
        if ((_order get "status") == "reserved") then {
            [_state,_side,_pending,_order get "intent",_order get "destination",_order get "allowedSuccessors",
                _order get "planRevision",_order get "cost","existing commitment"] call DCAC_fnc_applyDistrictOrder;
        };
    };
};
private _heldObjective = "";
if (_pending != "") then {_heldObjective = (_orders get _pending) get "destination"};
if (_pending != "" && {((_orders get _pending) get "status") != "reserved"}) exitWith {};

private _support = (_state getOrDefault ["theaterSupport", createHashMap]) getOrDefault [_side, createHashMap];
private _policy = _support getOrDefault ["policy","neutral"];
private _funds = [_state,_side,_pending] call DCAC_fnc_districtBudget;
private _quotes = createHashMapFromArray [["town",40],["athira",20],["telos",30]];
private _position = _reserve get "location";
private _previous = _office get "intent";
private _result = [_state get "districtPlans", _reports, _credits, _quotes, _funds, _clock, _policy,
    _office get "mandatePriority", _previous, _position, _heldObjective] call DCAC_fnc_selectDistrictPlan;
_result params ["_intent", "_next", "_allowed", "_reason", "_alternatives"];
if (_pending != "" && {_intent != _previous || {_next != _heldObjective}}) then {
    private _index = _alternatives findIf {(_x select 0) == _previous};
    if (_index >= 0) then {
        private _oldGate = (_alternatives select _index) select 1;
        _reason = if (_oldGate != "eligible") then {_oldGate} else {"higher-ranked plan or revised district"};
    };
};
private _revision = _office get "revision";
if (_next != "" && {(_reserve get "personnel") < 16 || {"engagement" in _reserve}}) then {
    _intent = "hold";
    _next = "";
    _allowed = [];
    _reason = "reserve unavailable";
};
private _changed = _intent != _previous || {_allowed isNotEqualTo (_office getOrDefault ["allowed", []])} ||
    {_next != (_office getOrDefault ["objective", ""])};
if (_changed) then {_revision = _revision + 1};
private _cost = _quotes getOrDefault [_next,0];
if (_next == _position) then {_cost = 0};
private _reviewCredits = +_credits;
if !([_state,_side,_pending,_intent,_next,_allowed,_revision,_cost,_reason] call DCAC_fnc_applyDistrictOrder) exitWith {};
if (_changed) then {
    _office set ["revision", _revision];
    _office set ["intent", _intent];
    _office set ["objective", _next];
    _office set ["allowed", _allowed];
    private _evidence = [];
    private _ids = keys _reports;
    _ids sort true;
    {_evidence pushBack [_x, [_reports get _x, _clock] call DCAC_fnc_supportBelief]} forEach _ids;
    _history pushBack [_clock,"intent",_revision,_policy,_intent,_next,_allowed,_reason,_funds,_reviewCredits,_alternatives,_evidence];
    diag_log format ["[DCAC INTENT] side=%1 policy=%2 revision=%3 plan=%4 objective=%5 credits=%6",
        _side,_policy,_revision,_intent,_next,_credits];
};
