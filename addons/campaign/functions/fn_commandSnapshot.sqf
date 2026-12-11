// Only BLUFOR tracks and BLUFOR's intelligence are sent to command clients.
params ["_state", ["_runtime", createHashMap]];
private _formations = _state get "formations";
private _teams = _state getOrDefault ["jtfDeployments", createHashMap];
private _groups = _runtime getOrDefault ["jtfGroups", createHashMap];
private _names = createHashMapFromArray [["west_reserve", "BLUFOR reserve"]];
{_x params ["_id", "_name"]; _names set ["jtf_" + _id, _name]} forEach (call DCAC_fnc_jtfTeams);
private _ids = keys _formations;
_ids sort true;
private _tracks = [];
{
    private _formation = _formations get _x;
    if ((_formation get "side") != "west") then {continue};
    private _status = ([_state, _formation] call DCAC_fnc_formationTrack) select 1;
    private _position = [];
    private _teamId = _x select [4];
    if (_x select [0, 4] == "jtf_" && {_teamId in _teams}) then {
        private _team = _teams get _teamId;
        if ((_team get "stock") == 1) then {
            _position = [];
            _status = "Ready at depot";
        } else {
            private _order = (_state get "orders") get (_team get "order");
            private _phase = _order get "status";
            if (_phase == "failed") then {_position = []; _status = "Deployment lost"};
            if (_phase == "completed") then {_position = []; _status = "Awaiting deployment"};
            if (_teamId in _groups && {_phase in ["driving", "completed"]}) then {
                (_groups get _teamId) params ["_group", "_hulls"];
                private _crewVehicles = _hulls select {
                    alive _x && {((crew _x) findIf {alive _x && {group _x == _group}}) >= 0}
                };
                private _survivors = (units _group) select {alive _x};
                private _live = (_crewVehicles + _survivors) param [0, objNull];
                if (!isNull _live) then {
                    _position = ((getPosATL _live) select [0, 2]) apply {round _x};
                    _status = if (_phase == "completed") then {"Arrived | Live position"} else {
                        if (_crewVehicles isEqualTo [] || {!canMove _live} || {isNull driver _live}) then {
                            "Unable to move | Live position"
                        } else {"Driving to Gravia | Live position"}
                    };
                } else {_status = "Deployment lost"};
            };
            if ((_team get "snapshot") isEqualTo [[], []]) then {_status = "Deployment lost"};
        };
    };
    _tracks pushBack [_x, _position, format ["%1 | %2", _names getOrDefault [_x, _formation getOrDefault ["name", _x]], _status]];
} forEach _ids;
[_state getOrDefault ["commandLease", 0], _tracks,
    +(((_state get "locations") get "town") get "position"), +(((_state get "reports") get "west") select -1)]
