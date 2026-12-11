// Return only the friendly reserve and BLUFOR's own report. Copy arrays so
// subsequent location or intelligence edits cannot change a cached snapshot.
params ["_state"];
private _formations = _state get "formations";
private _formation = _formations get "west_reserve";
private _sites = _state get "locations";
private _report = ((_state get "reports") get "west") select -1;
private _jtf = [];
if ("jtfDeployments" in _state) then {
    private _teams = _state get "jtfDeployments";
    {
        _x params ["_id", "_label"];
        private _team = _teams get _id;
        private _unit = _formations get ("jtf_" + _id);
        private _status = if ((_team get "stock") == 1) then {"Ready at depot"} else {
            if ((_unit get "activeOrder") != "") then {"En route"} else {"Arrived"}
        };
        _jtf pushBack format ["%1: %2", _label, _status];
    } forEach (call DCAC_fnc_jtfTeams);
};
[_state getOrDefault ["commandLease", 0],
    +((_sites get (_formation get "location")) get "position"), _formation get "activeOrder",
    +((_sites get "town") get "position"), +_report, _jtf]
