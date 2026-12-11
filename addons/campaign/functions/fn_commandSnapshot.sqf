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
    ([_state, _formation] call DCAC_fnc_formationTrack) params ["_position", "_status"];
    private _teamId = _x select [4];
    if (_x select [0, 4] == "jtf_" && {_teamId in _teams}) then {
        private _team = _teams get _teamId;
        if ((_team get "stock") == 1) then {_status = "Ready at depot"};
        if ((_team get "stock") == 0 && {(_formation get "activeOrder") == ""}) then {
            _status = "Awaiting deployment";
            if ((_team get "snapshot") isEqualTo [[], []]) then {continue};
            if (_teamId in _groups) then {
                (_groups get _teamId) params ["_group", "_hulls"];
                private _crewVehicles = _hulls select {
                    alive _x && {((crew _x) findIf {alive _x && {group _x == _group}}) >= 0}
                };
                private _survivors = (units _group) select {alive _x};
                private _live = (_crewVehicles + _survivors) param [0, objNull];
                if (isNull _live) then {continue};
                _position = (getPosATL _live) select [0, 2];
                _position = _position apply {round _x};
                _status = "Arrived | Live position";
            };
        };
    };
    _tracks pushBack [_x, _position, format ["%1 | %2", _names getOrDefault [_x, _formation getOrDefault ["name", _x]], _status]];
} forEach _ids;
[_state getOrDefault ["commandLease", 0], _tracks,
    +(((_state get "locations") get "town") get "position"), +(((_state get "reports") get "west") select -1)]
