// Return only the friendly reserve and BLUFOR's own report. Copy arrays so
// subsequent location or intelligence edits cannot change a cached snapshot.
params ["_state"];
private _formation = (_state get "formations") get "west_reserve";
private _sites = _state get "locations";
private _report = ((_state get "reports") get "west") select -1;
[_state getOrDefault ["commandLease", 0],
    +((_sites get (_formation get "location")) get "position"), _formation get "activeOrder",
    +((_sites get "town") get "position"), +_report]
