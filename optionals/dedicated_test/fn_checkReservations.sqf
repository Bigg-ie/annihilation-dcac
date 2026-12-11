private _check = {
    params ["_ok","_label"];
    if (!_ok) then {throw ("DCAC reservation: " + _label)};
};
private _state = ["district_ledger"] call DCAC_fnc_newAltisFront;
[_state] call DCAC_fnc_initDistricts;
[_state,"west","afrf","us_joint"] call DCAC_fnc_initSupport;
private _depot = (_state get "locations") get "west_depot";
_depot set ["supply",100];
[_state] call DCAC_fnc_startWarMasters;
private _office = (_state get "districtOffices") get "west";
private _formation = (_state get "formations") get "west_reserve";
private _orders = _state get "orders";
private _first = _office get "order";
private _record = _orders get _first;
private _claims = _depot get "reservations";
private _balance = {[_state,"west"] call DCAC_fnc_districtBudget};
[(_record get "status") == "reserved" && {(_claims get _first) == 40} &&
    {(_depot get "supply") == 100} && {call _balance == 40} &&
    {(_state get "pendingMoves") isEqualTo []}, "opening physical 100, protected 20, reserved 40, free 40"] call _check;
[!([_state,"other_move","west_reserve","athira",30] call DCAC_fnc_scheduleMove), "formation already reserved"] call _check;
[!([_state,"west",_first,"alternatives","athira",[],2,81,"invalid replacement"] call DCAC_fnc_applyDistrictOrder) &&
    {(_office get "order") == _first} && {(_claims get _first) == 40}, "rejected replacement preserves incumbent"] call _check;
// Another claimant uses 5 units at the same depot. Reconsideration can reuse only its own claim.
_claims set ["other_service",5];
[call _balance == 35 && {([_state,"west",_first] call DCAC_fnc_districtBudget) == 75}, "other claims excluded"] call _check;
[_state,5] call DCAC_fnc_tickFront;
[_state,"west","town","district_office",5,3,"unavailable"] call DCAC_fnc_districtReport;
[_state,15] call DCAC_fnc_tickFront;
private _second = _office get "order";
private _new = _orders get _second;
[(_record get "status") == "cancelled" && {!(_first in _claims)} && {_second != _first} &&
    {(_new get "destination") == "athira"} && {(_new get "dispatchDue") == 30} &&
    {(_formation get "activeOrder") == _second} && {(_claims get _second) == 20} &&
    {(_depot get "supply") == 100} && {call _balance == 55}, "replacement physical 100, reserved 20, free 55"] call _check;
[!([_state,"west",_first,"hold","",[],2,0,"late cancel"] call DCAC_fnc_applyDistrictOrder), "stale cancellation"] call _check;
[_state,"west"] call DCAC_fnc_reviewDistricts;
[(_office get "sequence") == 2 && {(_new get "status") == "reserved"}, "repeated early review"] call _check;
[_state,30] call DCAC_fnc_tickFront;
[_state,"west"] call DCAC_fnc_reviewDistricts;
[(_new get "status") == "pending" && {(_new get "arrival") == 60} &&
    {(_depot get "supply") == 80} && {!(_second in _claims)} && {(_claims get "other_service") == 5} &&
    {count ((_state get "pendingMoves") select {_x == _second}) == 1} &&
    {!(_first in (_state get "pendingMoves"))}, "single debit and arrival"] call _check;
private _dispatchTrack = [_state, _formation] call DCAC_fnc_formationTrack;
[_state,45] call DCAC_fnc_tickFront;
private _travelTrack = [_state, _formation] call DCAC_fnc_formationTrack;
[(_dispatchTrack select 0) isEqualTo (_depot get "position") && {(_travelTrack select 0) isEqualTo [14075, 17450]},
    "tracking starts at dispatch time after reservation"] call _check;
[_state,60] call DCAC_fnc_tickFront;
[(_new get "status") == "completed" && {(_formation get "location") == "athira"}, "replacement arrived once"] call _check;

// A depleted formation loses its reservation without a spurious refund.
private _low = ["readiness"] call DCAC_fnc_newAltisFront;
[_low] call DCAC_fnc_initDistricts;
[_low] call DCAC_fnc_startWarMasters;
private _home = (_low get "locations") get "west_depot";
private _reserve = (_low get "formations") get "west_reserve";
private _id = _reserve get "activeOrder";
_reserve set ["personnel",8];
[_low,15] call DCAC_fnc_tickFront;
[(_reserve get "activeOrder") == "" && {(_home get "supply") == 500} &&
    {count (_home get "reservations") == 0} && {(((_low get "orders") get _id) get "status") == "cancelled"},
    "readiness releases lock and claim"] call _check;

// Score 5 vs 4 is insufficient to replace a valid order. Score 4 vs 0 is sufficient.
private _plans = _state get "districtPlans";
private _reports = (((_state get "districtOffices") get "east") get "reports");
private _quotes = createHashMapFromArray [["town",40],["athira",20],["telos",30]];
private _keep = [_plans,_reports,[],_quotes,100,30,"afrf","town","shared","east_depot","town"] call DCAC_fnc_selectDistrictPlan;
private _switch = [_plans,_reports,[],_quotes,100,30,"pla","town","alternatives","east_depot","athira"] call DCAC_fnc_selectDistrictPlan;
[(_keep select 0) == "shared" && {(_switch select 0) == "shared"}, "incumbent margin"] call _check;

// A move already paid for under the previous district format must finish
// on its original deadline. Only its follow-on order enters the new ledger.
private _legacy = ["legacy_in_transit"] call DCAC_fnc_newAltisFront;
[_legacy] call DCAC_fnc_initDistricts;
private _oldOffice = (_legacy get "districtOffices") get "west";
private _oldHome = (_legacy get "locations") get "west_depot";
[_legacy,"west_district_1","west_reserve","athira",30] call DCAC_fnc_scheduleMove;
_oldOffice set ["order","west_district_1"];
_oldOffice set ["sequence",1];
_oldOffice set ["intent","alternatives"];
_oldHome set ["supply",480];
[_legacy] call DCAC_fnc_startWarMasters;
[_legacy,15] call DCAC_fnc_tickFront;
[(_oldHome get "supply") == 480 && {(_oldOffice get "order") == "west_district_1"}, "legacy trip keeps original charge"] call _check;
[_legacy,30] call DCAC_fnc_tickFront;
private _followOn = (_legacy get "orders") get (_oldOffice get "order");
[(_oldOffice get "credits") isEqualTo ["athira"] && {(_followOn get "status") == "reserved"} &&
    {(_oldHome get "supply") == 480}, "legacy arrival reserves next leg without another debit"] call _check;
diag_log "[DCAC TEST] PASS: district reservation, atomic replacement, release and exactly-once dispatch";
true
