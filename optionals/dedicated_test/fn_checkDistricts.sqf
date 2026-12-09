private _check = {
    params ["_pass","_label"];
    if (!_pass) then {throw ("DCAC district: " + _label)};
};
{
    _x params ["_policy","_expected","_target","_cost"];
    private _state = ["intent_" + _policy] call DCAC_fnc_newAltisFront;
    [_state] call DCAC_fnc_initDistricts;
    // Only the policy changes across these runs.
    {[_state,_x,_policy,"us_joint"] call DCAC_fnc_initSupport} forEach ["west","east"];
    [_state] call DCAC_fnc_startWarMasters;
    private _offices = _state get "districtOffices";
    private _west = _offices get "west";
    private _east = _offices get "east";
    private _orders = _state get "orders";
    private _firstId = _west get "order";
    private _first = _orders get _firstId;
    [(_west get "intent") == _expected && {(_east get "intent") == _expected} &&
        {(_first get "destination") == _target} && {(_first get "planRevision") == 1} &&
        {(_first get "cost") == _cost}, "opening " + _policy] call _check;
    [_state,15] call DCAC_fnc_tickFront;
    [count _orders == 2 && {(_west get "revision") == 1}, "one active assignment per reserve"] call _check;
    [([_state,"west","town","district_office",15,3,"unavailable"] call DCAC_fnc_districtReport), "side report accepted"] call _check;
    [!([_state,"west","town","district_office",15,3,"unavailable"] call DCAC_fnc_districtReport), "idempotent report"] call _check;
    [_state,45] call DCAC_fnc_tickFront;
    [(_west get "intent") == "alternatives" && {(_east get "intent") == _expected}, "convergence and private evidence"] call _check;
    [(_first get "status") == "completed" && {(_first get "intent") == _expected} &&
        {(_west get "revision") == 2}, "immutable dispatched intent"] call _check;
    if (_target == "town") then {
        [(_west get "credits") isEqualTo [] && {(_east get "credits") isEqualTo ["town"]},
            "closed district cannot earn a credit"] call _check;
    };
    // The invalidated arrival can require three 45-second legs. Refresh only
    // the still-available districts before the opening manifest expires.
    [_state,105] call DCAC_fnc_tickFront;
    {[_state,"west",_x,"district_office",105,3,"available"] call DCAC_fnc_districtReport} forEach ["athira","telos"];
    [_state,135] call DCAC_fnc_tickFront;
    [(_west get "intent") == "complete" && {(_east get "intent") == "complete"} &&
        {(_west get "credits") isEqualTo ["athira","telos"]}, "two functioning districts"] call _check;
    private _settled = count _orders;
    [_state,150] call DCAC_fnc_tickFront;
    [count _orders == _settled && {count (_west get "credits") == 2}, "phase stops once"] call _check;
} forEach [["us_joint","alternatives","athira",20],["afrf","continuity","town",40],["pla","shared","town",40]];

private _state = ["selector"] call DCAC_fnc_newAltisFront;
[_state] call DCAC_fnc_initDistricts;
private _office = (_state get "districtOffices") get "west";
private _plans = _state get "districtPlans";
private _reports = _office get "reports";
private _quotes = createHashMapFromArray [["town",40],["athira",20],["telos",30]];
private _select = {params ["_p","_funds","_time"]; [_p,_reports,[],_quotes,_funds,_time,"afrf","town",""] call DCAC_fnc_selectDistrictPlan};
private _normal = [_plans,100,0] call _select;
private _reverse = +_plans;
reverse _reverse;
[([_reverse,100,0] call _select) isEqualTo _normal, "order-independent replay"] call _check;
[(([_plans,50,0] call _select) select 0) == "alternatives" &&
    {(([_plans,49,0] call _select) select 0) == "hold"}, "one affordable two-district plan or hold"] call _check;
[(([_plans,100,121] call _select) select 0) == "hold" &&
    {(([_plans,100,120] call _select) select 0) == "continuity"}, "stale evidence boundary"] call _check;
// Losing an already credited district invalidates it without cancelling travel or charging again.
[_state] call DCAC_fnc_startWarMasters;
[_state,60] call DCAC_fnc_tickFront;
private _lost = (_office get "credits") select 0;
private _travelling = _office get "order";
private _depot = (_state get "locations") get "west_depot";
private _stock = _depot get "supply";
[_state,"west",_lost,"district_office",60,3,"unavailable"] call DCAC_fnc_districtReport;
[_state,75] call DCAC_fnc_tickFront;
[(_office get "credits") isEqualTo [] && {(_office get "order") == _travelling} &&
    {(_depot get "supply") == _stock}, "loss recorded during an outstanding assignment"] call _check;
diag_log "[DCAC TEST] PASS: three theater intents, district orders, side-private replanning and mandate completion";
true
