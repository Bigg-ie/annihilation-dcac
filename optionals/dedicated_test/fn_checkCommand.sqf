private _state = ["command_acceptance"] call DCAC_fnc_newAltisFront;
_state set ["commander", 0];
[_state] call DCAC_fnc_startWarMasters;
_state set ["commander", -1];
private _require = {
    params ["_ok", "_name"];
    if (!_ok) then {throw format ["Command test: %1", _name]};
};
[_state, 4, "move", 0, "town"] call DCAC_fnc_commandOrder;
[!("west_player_1" in (_state get "orders")), "move without command"] call _require;
[_state, 4, "claim", 0, ""] call DCAC_fnc_commandOrder;
[_state, 5, "claim", 1, ""] call DCAC_fnc_commandOrder;
[(_state get "commander") == 4, "exclusive claim"] call _require;
[_state, 15] call DCAC_fnc_tickFront;
[!("west_initiate_15" in (_state get "orders")), "AI suppressed while claimed"] call _require;
[_state, 4, "move", 0, "town"] call DCAC_fnc_commandOrder;
[!("west_player_1" in (_state get "orders")), "stale lease rejected"] call _require;
[_state, 4, "move", 1, "town"] call DCAC_fnc_commandOrder;
[_state, 4, "move", 1, "town"] call DCAC_fnc_commandOrder;
private _orders = _state get "orders";
private _west = (_state get "formations") get "west_reserve";
private _before = [_state] call DCAC_fnc_commandSnapshot;
[(_before select 1) isEqualTo [["west_reserve", [14200, 16200], "BLUFOR reserve | En route to Gravia (estimated)"]],
    "map shows pending order at origin without exposing enemy movement"] call _require;
[("west_player_1" in _orders) && {!("west_player_2" in _orders)}, "one assignment"] call _require;
[_state, 4, "release", 1, ""] call DCAC_fnc_commandOrder;
[_state, 30] call DCAC_fnc_tickFront;
[(_state get "commander") == -1 && {(_west get "activeOrder") == "west_player_1"} &&
    {((_orders get "west_player_1") get "arrival") == 45}, "handback preserves the order and deadline"] call _require;
private _halfway = [_state] call DCAC_fnc_commandSnapshot;
private _midpoint = ((_halfway select 1) select 0) select 1;
[_midpoint isEqualTo [14340, 16930] && {((_before select 1) select 0) select 1 isEqualTo [14200, 16200]},
    "in-transit position tracks the clock and older views stay stable"] call _require;
[([_state, 45] call DCAC_fnc_tickFront) isEqualTo ["west_player_1"], "player order completes once"] call _require;
private _after = [_state] call DCAC_fnc_commandSnapshot;
[(_after select 1) isEqualTo [["west_reserve", [14480, 17660], "BLUFOR reserve | At Gravia"]] &&
    {(_after select 3) isEqualTo [45, "east", 32]} &&
    {(_before select 3) isEqualTo [0, "east", 12]}, "map gains arrival and current friendly intelligence"] call _require;
[([_state, 45] call DCAC_fnc_tickFront) isEqualTo [], "arrival is not replayed"] call _require;
private _depot = (_state get "locations") get "west_depot";
_depot set ["supply", 0];
[_state, 60] call DCAC_fnc_tickFront;
[(_west get "activeOrder") == "west_withdraw_60", "AI resumes decisions"] call _require;
private _aiTrack = ([_state, _west] call DCAC_fnc_formationTrack);
[(_aiTrack select 0) isEqualTo [14480, 17660] && {(_aiTrack select 1) == "En route to West depot (estimated)"},
    "AI-issued orders use the same tracking path"] call _require;
diag_log "[DCAC TRACKING TEST] PASS: friendly tracks update from origin through midpoint and arrival for player and AI orders";
diag_log "[DCAC TEST] PASS: command authority, stale requests, handback and AI resumption";
true
