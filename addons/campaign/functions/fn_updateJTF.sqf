params ["_state", "_runtime", ["_checkpoint", false]];
if !("jtfDeployments" in _state) exitWith {};
private _teams = _state get "jtfDeployments";
private _groups = _runtime getOrDefault ["jtfGroups", createHashMap, true];
private _orders = _state get "orders";
private _town = ((_state get "locations") get "town") get "position";
{
    _x params ["_id"];
    private _entry = _teams get _id;
    private _order = _orders getOrDefault [_entry get "order", createHashMap];
    if ((_order getOrDefault ["status", ""]) != "completed") then {continue};
    if !(_id in _groups) then {
        private _snapshot = _entry get "snapshot";
        if (_snapshot isEqualTo [[], []]) then {continue};
        private _location = +_town;
        _location set [0, (_location select 0) - 130];
        _location set [1, (_location select 1) + (120 * _forEachIndex) - 60];
        private _spawned = [_x, _location, _snapshot] call DCAC_fnc_materializeJTF;
        if (_spawned isEqualTo []) then {continue};
        _groups set [_id, _spawned];
        if (_snapshot isEqualTo []) then {
            _entry set ["snapshot", _spawned call DCAC_fnc_snapshotJTF];
        };
        diag_log format ["[DCAC JTF] %1 materialized for %2", _id, _entry get "order"];
    };
    if (_checkpoint) then {
        private _snapshot = (_groups get _id) call DCAC_fnc_snapshotJTF;
        _entry set ["snapshot", _snapshot];
        ((_state get "formations") get ("jtf_" + _id)) set ["personnel", count (_snapshot select 1)];
    };
} forEach (call DCAC_fnc_jtfTeams);
