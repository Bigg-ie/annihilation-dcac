private _check = {
    params ["_condition", "_case"];
    if (!_condition) then {throw ("DCAC support: " + _case)};
};
{
    _x params ["_policy", "_first"];
    private _state = ["policy_" + _policy] call DCAC_fnc_newAltisFront;
    [_state, "west", _policy, "us_joint"] call DCAC_fnc_initSupport;
    [_state] call DCAC_fnc_startWarMasters;
    private _office = (_state get "theaterSupport") get "west";
    private _trip = +(_office get "transit");
    [(_trip select 0) == _first, "identical inventory, " + _policy] call _check;
    [([_state, "west", _policy, "us_joint"] call DCAC_fnc_initSupport), "idempotent init"] call _check;
    [!([_state, "west", _policy, "pla"] call DCAC_fnc_initSupport), "protect previous opening"] call _check;
    [_state, 15] call DCAC_fnc_tickFront;
    [(_office get "transit") isEqualTo _trip && {count (_office get "history") == 1}, "single transport"] call _check;
    [_state, 120] call DCAC_fnc_tickFront;
    private _depot = (_state get "locations") get "west_depot";
    [(_office get "depotPersonnel") == 12 && {(_office get "reliefDelivered") == 20} &&
        {(_depot get "supply") == 520} && {(_office get "waiting") isEqualTo [0,0,0,0]} &&
        {(_office get "transit") isEqualTo []}, "all opening lots conserved"] call _check;
    [_state, 120] call DCAC_fnc_tickFront;
    [count (_office get "history") == 8, "exactly four departures and arrivals"] call _check;
} forEach [["us_joint",0],["afrf",1],["pla",2]];

private _state = ["shortages"] call DCAC_fnc_newAltisFront;
[_state, "west", "us_joint", "pla"] call DCAC_fnc_initSupport;
private _office = (_state get "theaterSupport") get "west";
private _depot = (_state get "locations") get "west_depot";
private _reserve = (_state get "formations") get "west_reserve";
_depot set ["supply", 0];
[_state] call DCAC_fnc_startWarMasters;
[(_office get "transit") isEqualTo [2,80,30], "stock shortage overrides policy and uses selected inventory"] call _check;
[_state, 30] call DCAC_fnc_tickFront;
[(_depot get "supply") == 40 && {(_reserve get "activeOrder") != ""}, "delivery unlocks Gravia movement"] call _check;

_state = ["short_staffed"] call DCAC_fnc_newAltisFront;
[_state, "west", "us_joint", "afrf"] call DCAC_fnc_initSupport;
_office = (_state get "theaterSupport") get "west";
_reserve = (_state get "formations") get "west_reserve";
_reserve set ["personnel", 12];
[_state] call DCAC_fnc_startWarMasters;
[(_office get "transit") isEqualTo [1,16,30], "shortage selects finite replacements"] call _check;
[_state, 30] call DCAC_fnc_tickFront;
[(_reserve get "personnel") == 28 && {(_office get "depotPersonnel") == 0}, "replacements assigned at depot"] call _check;

// Same stock, same report and one replacement lot. Only the policy differs.
{
    private _trial = ["competing_budgets"] call DCAC_fnc_newAltisFront;
    [_trial, "west", _x, "afrf"] call DCAC_fnc_initSupport;
    private _support = (_trial get "theaterSupport") get "west";
    _support set ["waiting", [0,16,0,0]];
    private _home = (_trial get "locations") get "west_depot";
    _home set ["supply", 50];
    [_trial] call DCAC_fnc_startWarMasters;
    private _opening = (_trial get "decisions") select 0;
    if (_x == "afrf") then {
        [(_opening get "action") == "hold" && {(_opening get "spendable") == 30} &&
            {(_home get "supply") == 50}, "protect replacement commitment"] call _check;
        [_trial, 30] call DCAC_fnc_tickFront;
        [(_support get "protectedStock") == 0 && {(_home get "supply") == 10},
            "release protection and move after receipt"] call _check;
    } else {
        [(_opening get "action") == "initiate" && {(_opening get "spendable") == 50} &&
            {(_home get "supply") == 10}, "no open recovery obligation"] call _check;
    };
} forEach ["us_joint", "afrf"];

private _legacy = ["legacy"] call DCAC_fnc_newAltisFront;
// One side receives conflicting manifests while the other can still act.
private _fog = ["support_reports"] call DCAC_fnc_newAltisFront;
{[_fog, _x, "us_joint", "us_joint"] call DCAC_fnc_initSupport} forEach ["west","east"];
private _west = (_fog get "theaterSupport") get "west";
private _east = (_fog get "theaterSupport") get "east";
_west set ["waiting", [4,0,0,0]];
[_fog, "west", 0, "second_source", 0, 3, "resolved"] call DCAC_fnc_supportReport;
[_fog] call DCAC_fnc_startWarMasters;
private _held = (_west get "history") select 0;
[(_held select 1) == "awaiting reports" && {(_west get "transit") isEqualTo []} &&
    {(_west get "protectedStock") == 0} && {(_east get "transit") isEqualTo [0,4,30]}, "private conflicting evidence"] call _check;
[_fog, 15] call DCAC_fnc_tickFront;
[count (_west get "history") == 1, "identical hold suppressed"] call _check;
[!([_fog, "west", 0, "second_source", 16, 3, "needed"] call DCAC_fnc_supportReport), "future observation rejected"] call _check;
[_fog, "west", 0, "second_source", 15, 3, "needed"] call DCAC_fnc_supportReport;
[!([_fog, "west", 0, "second_source", 15, 3, "needed"] call DCAC_fnc_supportReport), "delivery retry"] call _check;
[_fog, 30] call DCAC_fnc_tickFront;
[(_west get "transit") isEqualTo [0,4,60], "newer observation releases recovery"] call _check;
private _sources = (_west get "reports") select 0;
[(([_sources, 135] call DCAC_fnc_supportBelief) select 1) == 2 &&
    {(([_sources, 136] call DCAC_fnc_supportBelief) select 0) == "unknown"}, "age boundary"] call _check;
diag_log "[DCAC TEST] PASS: private support reports, conflicting claims, expiry and renewed recovery";

[_legacy] call DCAC_fnc_startWarMasters;
[!("theaterSupport" in _legacy), "original fixture"] call _check;
diag_log "[DCAC TEST] PASS: three faction policies, independent inventories, finite support and campaign effects";
true
