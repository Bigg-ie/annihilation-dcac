// Mirror the fixture to exercise all four decisions for each side.
{
    private _side = _x;
    private _other = if (_side == "west") then {"east"} else {"west"};
    private _state = ["war_master_" + _side] call DCAC_fnc_newAltisFront;
    private _town = (_state get "locations") get "town";
    _town set ["owner", _other];
    [_state] call DCAC_fnc_startWarMasters;
    private _depot = (_state get "locations") get (_side + "_depot");
    private _formation = (_state get "formations") get (_side + "_reserve");
    private _decision = {
        private _history = (_state get "decisions") select {(_x get "side") == _side};
        _history select (count _history - 1)
    };
    private _check = {
        params ["_ok", "_case"];
        if (!_ok) then {throw format ["DCAC WM FAIL: %1 %2", _side, _case]};
    };

    private _opening = call _decision;
    [(_opening get "action") == "initiate", "hostile opening"] call _check;
    [(_opening get "report") isEqualTo [0,_other,12] && {(_opening get "supply") == 500} &&
        {(_opening get "personnel") == 32} && {(_opening get "reason") != ""}, "decision evidence"] call _check;
    private _otherOpening = ((_state get "decisions") select {(_x get "side") == _other}) select 0;
    [(_otherOpening get "action") == "reinforce", "friendly town under pressure"] call _check;
    [_state] call DCAC_fnc_startWarMasters;
    [_state, 15] call DCAC_fnc_tickFront;
    [(count (_state get "orders")) == 2 && {(_depot get "supply") == 460}, "no duplicate orders or cost"] call _check;
    [_state, 30] call DCAC_fnc_tickFront;
    [((call _decision) get "action") == "hold" && {(_formation get "location") == "town"}, "hold after arrival"] call _check;

    _depot set ["supply", 10];
    [_state, 45] call DCAC_fnc_tickFront;
    private _withdraw = call _decision;
    [(_withdraw get "action") == "withdraw" && {(_withdraw get "cost") == 0}, "withdraw on stock loss"] call _check;
    [_state, 75] call DCAC_fnc_tickFront;
    [(_formation get "location") == (_side + "_depot") && {((call _decision) get "action") == "hold"}, "low stock holds at depot"] call _check;

    // Identical report and positions. Changing depot stock alone enables the counterattack.
    _depot set ["supply", 80];
    [_state, 90] call DCAC_fnc_tickFront;
    private _counter = call _decision;
    [(_counter get "action") == "initiate" && {(_counter get "report") isEqualTo (_withdraw get "report")} &&
        {(_depot get "supply") == 40}, "counterattack on resupply"] call _check;
    private _arrived = [_state, 120] call DCAC_fnc_tickFront;
    [(_counter get "order") in _arrived && {(_formation get "location") == "town"}, "counterattack arrived"] call _check;
    [([_state, 120] call DCAC_fnc_tickFront) isEqualTo [], "repeat planning tick"] call _check;

    // Verify the depot commander never reads the opponent's private report or actual town owner.
    private _blind = ["report_test"] call DCAC_fnc_newAltisFront;
    private _home = (_blind get "locations") get (_side + "_depot");
    _home set ["supply", 0];
    [_blind] call DCAC_fnc_startWarMasters;
    ((_blind get "reports") get _side) set [0, [0,_side,0]];
    ((_blind get "reports") get _other) set [0, [0,_other,1]];
    _home set ["supply", 80];
    [_blind, 135] call DCAC_fnc_tickFront;
    private _history = (_blind get "decisions") select {(_x get "side") == _side};
    [(_history findIf {(_x get "order") != ""}) < 0, "only own report used"] call _check;
    [((_history select (count _history - 1)) get "reason") == "no current Gravia report", "stale report"] call _check;
    ((_blind get "reports") get _side) set [0, [135,_other,1]];
    private _reserve = (_blind get "formations") get (_side + "_reserve");
    _reserve set ["personnel", 8];
    [_blind, 150] call DCAC_fnc_tickFront;
    [(_reserve get "activeOrder") == "", "depleted reserve holds"] call _check;
    _reserve set ["personnel", 32];
    [_blind, 165] call DCAC_fnc_tickFront;
    [(_reserve get "activeOrder") != "", "restored reserve can initiate"] call _check;
} forEach ["west","east"];
diag_log "[DCAC TEST] PASS: both War Masters, private reports, withdrawal and counterattack";
true
