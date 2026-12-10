// Three distinct dedicated processes share this disposable Alpha slot.
private _state = DCAC_campaign;
private _session = DCAC_session;
private _deadline = diag_tickTime + 20;
waitUntil {uiSleep 0.1; (_session get "checkpoint") isNotEqualTo [] || {diag_tickTime >= _deadline}};
if ((_session get "checkpoint") isEqualTo []) then {throw "district initial checkpoint"};
private _office = (_state get "districtOffices") get "west";
private _east = (_state get "districtOffices") get "east";
private _depot = (_state get "locations") get "west_depot";
private _reserve = (_state get "formations") get "west_reserve";
private _id = "west_district_1";
private _orders = _state get "orders";
private _check = {params ["_ok","_label"]; if (!_ok) then {throw ("district slot: " + _label)}};
private _claim = {
    [_state,4,"claim",_state getOrDefault ["commandLease",0],""] call DCAC_fnc_commandOrder;
    [(_state get "commander") == 4,"claim"] call _check;
};
private _release = {[_state,4,"release",_state get "commandLease",""] call DCAC_fnc_commandOrder};
private _save = {private _ok = [_state,_session] call DCAC_fnc_saveCampaignSlot; [_ok,"flush"] call _check};
private _evidence = {
    private _westReport = ((_office get "reports") get "town") getOrDefault ["local_office",[]];
    [_westReport isEqualTo [16,3,"unavailable",16] &&
        {!("local_office" in ((_east get "reports") get "town"))},"side-private evidence"] call _check;
};
[(_state get "commander") == -1,"owner cleared"] call _check;
private _generation = (_session get "checkpoint") select 1;
if (_generation == 1) exitWith {
    [_state,16] call DCAC_fnc_tickFront;
    [_state,"west","town","local_office",16,3,"unavailable"] call DCAC_fnc_districtReport;
    call _claim;
    [_state,4,"move",_state get "commandLease","town"] call DCAC_fnc_commandOrder;
    call _release;
    call _claim;
    private _order = _orders get _id;
    [(_office get "order") == _id && {(_reserve get "activeOrder") == _id} &&
        {(_office get "sequence") == 1} && {!("west_player_1" in _orders)} &&
        {(_order get "dispatchDue") == 30} && {(_order get "destination") == "athira"} &&
        {((_depot get "reservations") get _id) == 20} && {(_depot get "supply") == 500},"one reservation"] call _check;
    private _bad = _state call DCAC_fnc_copyCampaignData;
    (((_bad get "locations") get "west_depot") get "reservations") set [_id,19];
    [!([_bad,_session get "slot",2] call DCAC_fnc_validateCampaign),"mismatched debit rejected"] call _check;
    call _save;
    diag_log "[DCAC HANDOFF] PASS: reserved west_district_1 t=16 due=30 held=20 stock=500";
};
call _evidence;
private _order = _orders get _id;
call _claim;
if (_generation == 2) exitWith {
    [(_state get "clock") == 16 && {(_order get "status") == "reserved"} &&
        {(_office get "revision") == (_order get "planRevision")} &&
        {(_office get "order") == _id} && {(_reserve get "activeOrder") == _id},"restored reservation"] call _check;
    [_state,29] call DCAC_fnc_tickFront;
    [(_depot get "supply") == 500 && {(_order get "status") == "reserved"},"no early debit"] call _check;
    [_state,30] call DCAC_fnc_tickFront;
    call _release;
    [_state,"west"] call DCAC_fnc_reviewDistricts;
    [(_order get "status") == "pending" && {(_order get "arrival") == 60} &&
        {(_depot get "supply") == 480} && {count (_depot get "reservations") == 0} &&
        {count ((_state get "pendingMoves") select {_x == _id}) == 1},"single dispatch"] call _check;
    call _save;
    diag_log "[DCAC HANDOFF] PASS: dispatched west_district_1 t=30 due=60 held=0 stock=480";
};
[_generation == 3 && {(_state get "clock") == 30} && {(_order get "status") == "pending"},"restored dispatch"] call _check;
private _early = [_state,59] call DCAC_fnc_tickFront;
[(_depot get "supply") == 480,"in-transit balance before delivery"] call _check;
private _due = [_state,60] call DCAC_fnc_tickFront;
private _repeat = [_state,61] call DCAC_fnc_tickFront;
private _history = _office get "history";
[!(_id in _early) && {count (_due select {_x == _id}) == 1} && {!(_id in _repeat)} &&
    {(_order get "status") == "completed"} && {(_reserve get "location") == "athira"} &&
    {(_reserve get "activeOrder") == ""} && {(_office get "sequence") == 1} &&
    {(_office get "credits") isEqualTo ["athira"]} && {(_depot get "supply") == 540} &&
    {count (_history select {(_x select 1) == "dispatch" && {(_x select 3) == _id}}) == 1} &&
    {count (_history select {(_x select 1) == "arrival" && {(_x select 2) == _id}}) == 1},"single arrival"] call _check;
private _support = (_state get "theaterSupport") get "west";
[count ((_support get "history") select {_x isEqualTo [60,"arrived","delivery",60]}) == 1,"one support delivery"] call _check;
call _release;
[_state,75] call DCAC_fnc_tickFront;
[(_office get "sequence") == 2,"AI resumed subsequent planning"] call _check;
diag_log "[DCAC HANDOFF] PASS: arrived west_district_1 t=60 debit=20 resupply=60 stock=540 dispatches=1 arrivals=1";
