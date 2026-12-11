// Server-owned authority. The owner comes from Arma, never from the request.
params ["_state", "_owner", "_action", "_lease", "_destination"];
private _commander = _state getOrDefault ["commander", -1];
private _generation = _state getOrDefault ["commandLease", 0];
if (_action == "status") exitWith {"Command status refreshed"};
if (_action == "claim") exitWith {
    if (_commander == _owner) exitWith {"You already have command"};
    if (_commander != -1 || {_lease != _generation}) exitWith {"Command unavailable. Refresh the map."};
    _state set ["commander", _owner];
    _state set ["commandLease", _generation + 1];
    diag_log format ["[DCAC COMMAND] player owner %1 took command at campaign second %2", _owner, _state get "clock"];
    "You have BLUFOR command"
};
if (_commander != _owner || {_lease != _generation}) exitWith {"Take command before issuing an order"};
if (_action == "release") exitWith {
    _state set ["commander", -1];
    _state set ["commandLease", _generation + 1];
    private _reserve = (_state get "formations") get "west_reserve";
    diag_log format ["[DCAC COMMAND] AI resumed command at campaign second %1; active order=%2",
        _state get "clock", _reserve get "activeOrder"];
    "Command returned to AI. Active orders continue."
};
if (_action == "deploy") exitWith {
    private _teams = _state getOrDefault ["jtfDeployments", createHashMap];
    if !(_destination in _teams) exitWith {"JTF deployment unavailable"};
    private _team = _teams get _destination;
    if ((_team get "stock") == 0) exitWith {"That team has already been assigned"};
    private _formation = "jtf_" + _destination;
    private _order = "deploy_" + _destination;
    private _live = _state getOrDefault ["jtfLive", false];
    if !([_state, _order, _formation, "town", (_state get "clock") + 30, _live] call DCAC_fnc_scheduleMove)
        exitWith {"JTF deployment unavailable"};
    _team set ["stock", 0];
    _team set ["order", _order];
    diag_log format ["[DCAC JTF] %1 dispatched at campaign second %2", _order, _state get "clock"];
    format ["Deployment accepted: %1", _order]
};
if (_action != "move" || {!(_destination in ["west_depot", "town"])}) exitWith {"Invalid movement request"};
private _sequence = (_state getOrDefault ["playerOrderSequence", 0]) + 1;
private _order = format ["west_player_%1", _sequence];
private _clock = _state get "clock";
if !([_state, _order, "west_reserve", _destination, _clock + 30] call DCAC_fnc_scheduleMove) exitWith {
    "Reserve is already assigned or at that location"
};
_state set ["playerOrderSequence", _sequence];
diag_log format ["[DCAC COMMAND] %1 assigned to %2 at campaign second %3", _order, _destination, _clock];
format ["Order accepted: %1", _order]
