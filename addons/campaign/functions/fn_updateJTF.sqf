params ["_state", "_runtime", ["_checkpoint", false], ["_occupied", true]];
if !("jtfDeployments" in _state) exitWith {[]};
private _teams = _state get "jtfDeployments";
private _groups = _runtime getOrDefault ["jtfGroups", createHashMap, true];
private _orders = _state get "orders";
private _formations = _state get "formations";
private _sites = _state get "locations";
private _arrivals = [];
{
    _x params ["_id"];
    private _entry = _teams get _id;
    private _orderId = _entry get "order";
    private _order = _orders getOrDefault [_orderId, createHashMap];
    private _status = _order getOrDefault ["status", ""];
    if !(_status in ["driving", "completed"]) then {continue};
    private _driving = _status == "driving";
    private _formation = _formations get ("jtf_" + _id);
    private _destination = (_sites get (_order get "destination")) get "position";
    if !(_id in _groups) then {
        private _snapshot = _entry get "snapshot";
        if (_snapshot isEqualTo [[], []]) then {continue};
        private _site = [_destination, (_sites get (_formation get "location")) get "position"] select _driving;
        private _location = [(_site select 0) - 130, (_site select 1) + (120 * _forEachIndex) - 60];
        private _spawned = [_x, _location, _snapshot] call DCAC_fnc_materializeJTF;
        if (_spawned isEqualTo []) then {continue};
        _groups set [_id, _spawned];
        if (_driving) then {
            _spawned params ["_group", "_hulls"];
            private _hull = _hulls param [0, objNull];
            if (_snapshot isEqualTo [] && {!isNull _hull}) then {
                {
                    if (isNull objectParent _x) then {
                        _x assignAsCargo _hull;
                        _x moveInCargo _hull;
                    };
                } forEach units _group;
            };
            if (!isNull driver _hull) then {_group selectLeader (driver _hull)};
            private _target = +_destination;
            private _distance = 150;
            {
                private _candidate = _x distance2D _destination;
                if (_candidate < _distance) then {
                    _distance = _candidate;
                    _target = getPosATL _x;
                };
            } forEach (_destination nearRoads 150);
            _spawned set [2, _target];
            private _waypoint = _group addWaypoint [_target, 0];
            _waypoint setWaypointType "MOVE";
            _waypoint setWaypointBehaviour "CARELESS";
            _waypoint setWaypointSpeed "NORMAL";
            _waypoint setWaypointCompletionRadius 45;
            _group setCurrentWaypoint _waypoint;
        };
        if (_snapshot isEqualTo []) then {
            _entry set ["snapshot", _spawned call DCAC_fnc_snapshotJTF];
        };
        diag_log format ["[DCAC JTF] %1 materialized for %2", _id, _orderId];
    };
    private _spawned = _groups get _id;
    _spawned params ["_group", "_vehicles", ["_target", []]];
    if (_driving) then {
        if (_occupied isNotEqualTo (_spawned param [3, true])) then {
            {_x enableSimulationGlobal _occupied} forEach (_vehicles + units _group);
            _spawned set [3, _occupied];
        };
        if (_occupied || {_checkpoint}) then {
            private _hull = _vehicles param [0, objNull];
            if (((units _group) findIf {alive _x}) < 0) then {
                _order set ["status", "failed"];
                _formation set ["activeOrder", ""];
                _entry set ["snapshot", [[], []]];
                _formation set ["personnel", 0];
                diag_log format ["[DCAC JTF] %1 failed: team lost", _orderId];
            } else {
                if (_occupied && {alive _hull} && {!isNull driver _hull} && {alive driver _hull} &&
                    {group driver _hull == _group} && {_hull distance2D _target <= 60}) then {
                    _order set ["status", "completed"];
                    _order set ["arrival", _state get "clock"];
                    _formation set ["location", _order get "destination"];
                    _formation set ["activeOrder", ""];
                    _arrivals pushBack _orderId;
                    diag_log format ["[DCAC JTF] %1 confirmed at its destination", _orderId];
                };
            };
        };
    };
    if (_checkpoint && {(_order get "status") != "failed"}) then {
        private _snapshot = _spawned call DCAC_fnc_snapshotJTF;
        _entry set ["snapshot", _snapshot];
        _formation set ["personnel", count (_snapshot select 1)];
    };
} forEach ([_state] call DCAC_fnc_jtfTeams);
_arrivals
