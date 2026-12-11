params ["_state", "_slot", "_mode", ["_terrain", "Altis"]];
if !(_mode in [0, 1, 2, 3] && {(_state getOrDefault ["schemaVersion", 0]) isEqualTo 1}) exitWith {false};
if ((_state getOrDefault ["id", ""]) != _slot || {(_state getOrDefault ["terrain", ""]) != _terrain}) exitWith {false};
if ("terrainClimate" in _state && {!((_state get "terrainClimate") in ["arid", "temperate", "arctic", "tropical", "undetermined"])})
    exitWith {false};
private _clock = _state getOrDefault ["clock", -1];
if !(_clock isEqualType 0 && {_clock >= 0} && {floor _clock == _clock}) exitWith {false};
private _locations = _state getOrDefault ["locations", false];
private _formations = _state getOrDefault ["formations", false];
private _orders = _state getOrDefault ["orders", false];
private _queue = _state getOrDefault ["pendingMoves", false];
private _factions = _state getOrDefault ["factions", false];
private _reports = _state getOrDefault ["reports", false];
if !([_locations, _formations, _orders, _queue, _factions, _reports] isEqualTypeParams
    [createHashMap, createHashMap, createHashMap, [], createHashMap, createHashMap]) exitWith {false};
if ((["west_depot", "town", "east_depot"] findIf {
    private _location = _locations getOrDefault [_x, false];
    !(_location isEqualType createHashMap && {
        [_location getOrDefault ["owner", false], _location getOrDefault ["supply", false],
            _location getOrDefault ["position", false], _location getOrDefault ["name", false]]
        isEqualTypeParams ["", 0, [], ""]
    })
}) >= 0) exitWith {false};
if ((["west_reserve", "east_reserve"] findIf {
    private _formation = _formations getOrDefault [_x, false];
    !(_formation isEqualType createHashMap && {
        [_formation getOrDefault ["side", false], _formation getOrDefault ["location", false],
            _formation getOrDefault ["personnel", false], _formation getOrDefault ["activeOrder", false]]
        isEqualTypeParams ["", "", 0, ""]
    } && {(_formation get "location") in _locations})
}) >= 0) exitWith {false};
private _previous = _clock;
private _assigned = [];
private _valid = true;
{
    if !(_x isEqualType "") exitWith {_valid = false};
    private _order = _orders getOrDefault [_x, false];
    if !(_order isEqualType createHashMap) exitWith {_valid = false};
    private _id = _order getOrDefault ["formation", ""];
    private _arrival = _order getOrDefault ["arrival", -1];
    if !(_id in _formations && {!(_id in _assigned)} &&
        {((_formations get _id) getOrDefault ["activeOrder", ""]) == _x} &&
        {(_order getOrDefault ["destination", ""]) in _locations} &&
        {(_order getOrDefault ["status", ""]) == "pending"} &&
        {_arrival isEqualType 0} && {_arrival > _clock} && {_arrival >= _previous} &&
        {floor _arrival == _arrival}) exitWith {_valid = false};
    _previous = _arrival;
    _assigned pushBack _id;
} forEach _queue;
if (!_valid) exitWith {false};
// Reserved district orders hold stock and a formation before entering the arrival queue.
private _reserved = [];
if ("districtOffices" in _state || {"districtPlans" in _state}) then {
    private _offices = _state getOrDefault ["districtOffices",false];
    _valid = _offices isEqualType createHashMap && {(_state getOrDefault ["districtPlans",false]) isEqualType []};
    if (_valid) then {
        {
            private _side = _x;
            private _office = _offices getOrDefault [_side,false];
            if !(_office isEqualType createHashMap) exitWith {_valid = false};
            private _ref = _office getOrDefault ["order",false];
            private _formationId = _side + "_reserve";
            private _active = (_formations get _formationId) get "activeOrder";
            private _depot = _locations get (_side + "_depot");
            private _claims = _depot getOrDefault ["reservations",createHashMap];
            if !(_claims isEqualType createHashMap && {_ref isEqualType ""} &&
                {(_office getOrDefault ["reports",false]) isEqualType createHashMap} &&
                {(_office getOrDefault ["history",false]) isEqualType []} &&
                {(_office getOrDefault ["credits",false]) isEqualType []}) exitWith {_valid = false};
            private _order = _orders getOrDefault [_ref,createHashMap];
            if !(_order isEqualType createHashMap) exitWith {_valid = false};
            private _status = _order getOrDefault ["status",""];
            if (_ref != "" && {(_order getOrDefault ["formation",""]) != _formationId ||
                {!(_status in ["reserved","pending","completed"])} ||
                {_status != "completed" && {_ref != _active}}}) exitWith {_valid = false};
            if (_status == "reserved") then {
                private _cost = _order getOrDefault ["cost",-1];
                private _issued = _order getOrDefault ["issued",-1];
                private _due = _order getOrDefault ["dispatchDue",-1];
                if !(_cost isEqualType 0 && {_cost >= 0} && {_cost <= (_depot get "supply")} &&
                    {_issued isEqualType 0} && {_issued >= 0} && {_issued <= _clock} &&
                    {_due isEqualType 0} && {_due > _issued} && {floor _due == _due} &&
                    {(_order getOrDefault ["destination",""]) in _locations} &&
                    {(_order getOrDefault ["allowedSuccessors",false]) isEqualType []} &&
                    {(_order getOrDefault ["intent",false]) isEqualType ""} &&
                    {(_order getOrDefault ["planRevision",false]) isEqualType 0} &&
                    {(_claims getOrDefault [_ref,-1]) == _cost} && {count _claims == 1}) exitWith {_valid = false};
                _reserved pushBack _ref;
                _assigned pushBack _formationId;
            } else {
                if (count _claims != 0) exitWith {_valid = false};
            };
            if (!_valid) exitWith {};
        } forEach ["west","east"];
    };
};
if (!_valid) exitWith {false};
private _jtf = _state getOrDefault ["jtfDeployments", createHashMap];
private _live = _state getOrDefault ["jtfLive", false];
if !(_live isEqualType false && {_jtf isEqualType createHashMap} && {!_live || {count _jtf > 0}}) exitWith {false};
{
    if !(_y isEqualType createHashMap) exitWith {_valid = false};
    private _status = _y getOrDefault ["status",""];
    if (_status == "driving") then {
        private _id = _y getOrDefault ["formation", ""];
        if !(_id isEqualType "") exitWith {_valid = false};
        private _team = _jtf getOrDefault [_id select [4], createHashMap];
        if !(_live && {_id select [0, 4] == "jtf_"} && {_id in _formations} && {!(_id in _assigned)} &&
            {_team isEqualType createHashMap} && {(_team getOrDefault ["order", ""]) == _x} &&
            {((_formations get _id) getOrDefault ["activeOrder", ""]) == _x}) then {_valid = false};
        _assigned pushBack _id;
    };
    if (!_valid) exitWith {};
    if ((_status == "reserved" && {!(_x in _reserved)}) ||
        {_status == "pending" && {!(_x in _queue)}}) exitWith {_valid = false};
} forEach _orders;
if (!_valid) exitWith {false};
{
    if ((_y getOrDefault ["activeOrder", ""]) != "" && {!(_x in _assigned)}) exitWith {_valid = false};
} forEach _formations;
if (!_valid) exitWith {false};
if (_mode != 0) then {
    private _review = _state getOrDefault ["nextReview", -1];
    _valid = _review isEqualType 0 && {_review > _clock} &&
        {(_state getOrDefault ["decisions", false]) isEqualType []} &&
        {(_reports getOrDefault ["west", false]) isEqualType []} &&
        {(_reports getOrDefault ["east", false]) isEqualType []};
};
if (!_valid) exitWith {false};
if ("jtfDeployments" in _state &&
    {!(_mode == 2 && {_terrain == "Altis"} && {[_state] call DCAC_fnc_validateJTF})}) exitWith {false};
if !("engagement" in _state) exitWith {true};
private _engagement = _state get "engagement";
if !(_mode == 3 && {_engagement isEqualType createHashMap} &&
    {(_engagement getOrDefault ["mode", ""]) in ["virtual", "resolved"]} &&
    {(_engagement getOrDefault ["center", []]) isEqualTypeParams [0, 0]} &&
    {(_engagement getOrDefault ["generation", false]) isEqualType 0} &&
    {(_engagement getOrDefault ["started", false]) isEqualType 0} &&
    {(_engagement getOrDefault ["approaching", 0]) isEqualType false} &&
    {(_engagement getOrDefault ["formations", []]) isEqualTo ["west_reserve", "east_reserve"]}) exitWith {false};
private _roster = _engagement getOrDefault ["roster", false];
if !(_roster isEqualType createHashMap && {count _roster > 0}) exitWith {false};
{
    if !(_y isEqualType createHashMap && {
        [_y getOrDefault ["formation", false], _y getOrDefault ["class", false],
            _y getOrDefault ["alive", 0], _y getOrDefault ["damage", false],
            _y getOrDefault ["direction", false], _y getOrDefault ["lane", false],
            _y getOrDefault ["offset", false]] isEqualTypeParams ["", "", false, 0, 0, 0, 0]
    } && {(_y get "formation") in (_engagement get "formations")} &&
        {(_y getOrDefault ["position", []]) isEqualTypeParams [0, 0, 0]}) exitWith {_valid = false};
} forEach _roster;
_valid
