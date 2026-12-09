// Apply a reviewed proposal in the same unscheduled server transaction as selection.
// An empty destination releases an existing reservation. A different valid proposal
// replaces it only after all checks pass. Travel, once dispatched, is immutable.
params ["_state","_side","_expected","_intent","_next","_allowed","_revision","_cost","_reason"];
private _office = (_state get "districtOffices") get _side;
if ((_office get "order") != _expected) exitWith {false};
private _formationId = _side + "_reserve";
private _formation = (_state get "formations") get _formationId;
if ((_formation get "activeOrder") != _expected) exitWith {false};

private _clock = _state get "clock";
private _orders = _state get "orders";
private _depot = (_state get "locations") get (_side + "_depot");
private _claims = _depot getOrDefault ["reservations", createHashMap];
private _old = _orders getOrDefault [_expected, createHashMap];
private _history = _office get "history";
if (_expected != "" && {(_old getOrDefault ["status",""]) != "reserved" ||
    {(_claims getOrDefault [_expected,-1]) != (_old get "cost")}}) exitWith {false};
if (_next != "" && {!(_next in (_office get "reports")) ||
    {_cost < 0} || {_cost > ([_state,_side,_expected] call DCAC_fnc_districtBudget)} ||
    {(_formation get "personnel") < 16} || {"engagement" in _formation}}) exitWith {false};

if (_expected != "" && {_next == (_old get "destination")} && {_intent == (_old get "intent")} &&
    {_cost == (_old get "cost")}) exitWith {
    _old set ["planRevision",_revision];
    _old set ["allowedSuccessors",+_allowed];
    if (_clock >= (_old get "dispatchDue")) then {
        private _stock = _depot get "supply";
        _claims deleteAt _expected;
        _depot set ["supply",_stock - _cost];
        _old set ["status","pending"];
        _old set ["dispatched",_clock];
        _old set ["arrival",_clock + 30];
        [_state,_expected] call DCAC_fnc_queueArrival;
        _history pushBack [_clock,"dispatch",_revision,_expected,_next,_cost,_stock,_stock - _cost];
    };
    true
};

private _sequence = (_office get "sequence") + 1;
private _id = format ["%1_district_%2",_side,_sequence];
if (_next != "" && {_next != (_formation get "location")} && {_id in _orders}) exitWith {false};
if (_expected != "") then {
    _claims deleteAt _expected;
    _old set ["status","cancelled"];
    _old set ["cancelled",_clock];
    _old set ["cancelReason",_reason];
    _office set ["order",""];
    _formation set ["activeOrder",""];
    _history pushBack [_clock,"release",_expected,_old get "cost",_reason];
};
if (_next == "") exitWith {true};
if (_next == (_formation get "location")) exitWith {
    private _credits = _office get "credits";
    _credits pushBackUnique _next;
    _history pushBack [_clock,"local service",_revision,_next,+_credits];
    true
};
_orders set [_id,createHashMapFromArray [
    ["formation",_formationId], ["destination",_next], ["issued",_clock], ["dispatchDue",_clock + 15],
    ["status","reserved"], ["cost",_cost], ["intent",_intent], ["planRevision",_revision], ["allowedSuccessors",+_allowed]
]];
_claims set [_id,_cost];
_depot set ["reservations",_claims];
_formation set ["activeOrder",_id];
_office set ["order",_id];
_office set ["sequence",_sequence];
_history pushBack [_clock,"reserve",_revision,_id,_next,_cost];
true
