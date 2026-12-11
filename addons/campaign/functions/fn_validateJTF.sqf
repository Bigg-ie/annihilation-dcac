params ["_state"];
private _teams = _state get "jtfDeployments";
if !((_state getOrDefault ["jtfClimate", "temperate"]) in ["arid", "temperate"] &&
    {(_state getOrDefault ["jtfRosterVersion", 1]) in [1, 2]}) exitWith {false};
private _specs = [_state] call DCAC_fnc_jtfTeams;
if !(_teams isEqualType createHashMap && {count _teams == count _specs}) exitWith {false};
private _formations = _state get "formations";
private _orders = _state get "orders";
private _invalid = _specs apply { call {
    _x params ["_id", "", "", "", "_hull", "_personnel"];
    private _entry = _teams getOrDefault [_id, false];
    private _formationId = "jtf_" + _id;
    private _formation = _formations getOrDefault [_formationId, false];
    if !(_entry isEqualType createHashMap && {_formation isEqualType createHashMap}) exitWith {true};
    private _stock = _entry getOrDefault ["stock", -1];
    private _orderId = _entry getOrDefault ["order", false];
    private _snapshot = _entry getOrDefault ["snapshot", false];
    private _active = _formation getOrDefault ["activeOrder", false];
    private _location = _formation getOrDefault ["location", ""];
    private _strength = _formation getOrDefault ["personnel", -1];
    if !(_stock in [0, 1] && {_orderId isEqualType ""} && {_snapshot isEqualType []} &&
        {(_formation getOrDefault ["side", ""]) == "west"} &&
        {_strength isEqualType 0 && {_strength >= 0} && {_strength <= _personnel}}) exitWith {true};
    if (_stock == 1) exitWith {
        _orderId != "" || {_active isNotEqualTo ""} || {_location != "west_depot"} || {_snapshot isNotEqualTo []}
    };
    if (_orderId != "deploy_" + _id || {!(_orderId in _orders)}) exitWith {true};
    private _order = _orders get _orderId;
    if ((_order getOrDefault ["formation", ""]) != _formationId || {(_order getOrDefault ["destination", ""]) != "town"})
        exitWith {true};
    private _status = _order getOrDefault ["status", ""];
    if (_status == "pending") exitWith {
        (_state getOrDefault ["jtfLive", false]) || {_active isNotEqualTo _orderId} || {_location != "west_depot"} || {_snapshot isNotEqualTo []}
    };
    private _live = _order getOrDefault ["live", false];
    if !(_live isEqualType false && {_live isEqualTo (_state getOrDefault ["jtfLive", false])}) exitWith {true};
    if (_status == "driving" && {!_live || {_active isNotEqualTo _orderId} || {_location != "west_depot"} || {"arrival" in _order}}) exitWith {true};
    if (_status == "completed" && {_active isNotEqualTo "" || {_location != "town"}}) exitWith {true};
    if (_status == "failed" && {!_live || {_active isNotEqualTo ""} || {_location != "west_depot"} || {_snapshot isNotEqualTo [[], []]}}) exitWith {true};
    if !(_status in ["completed", "driving", "failed"]) exitWith {true};
    if (_snapshot isEqualTo []) exitWith {false};
    if !(_snapshot isEqualTypeParams [[], []]) exitWith {true};
    _snapshot params ["_hulls", "_members"];
    if (count _hulls > 1 || {count _members != _strength}) exitWith {true};
    if ((_hulls findIf {!(_x isEqualTypeParams ["", [], 0, 0, 0]) ||
        {(_x select 0) != _hull} || {!((_x select 1) isEqualTypeParams [0, 0, 0])}}) >= 0) exitWith {true};
    (_members findIf {
        if !(_x isEqualTypeParams ["", [], 0, 0, [], []] &&
            {(_x select 1) isEqualTypeParams [0, 0, 0]}) exitWith {true};
        private _seat = _x select 5;
        _seat isNotEqualTo [] && {
            !(_seat isEqualTypeParams [0, "", 0, []]) ||
            {(_seat select 0) != 0} || {_hulls isEqualTo []}
        }
    }) >= 0
}};
!(true in _invalid)
