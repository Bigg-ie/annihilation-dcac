// Read this side's latest Gravia report. A reserve in town can update it locally.
params ["_state", "_side", "_opponent"];
private _clock = _state get "clock";
private _locations = _state get "locations";
private _formations = _state get "formations";
private _id = _side + "_reserve";
private _formation = _formations get _id;
if ((_formation get "activeOrder") != "") exitWith {};
private _atTown = (_formation get "location") == "town";
private _depotId = _side + "_depot";
private _depot = _locations get _depotId;
private _supply = _depot get "supply";
private _support = (_state getOrDefault ["theaterSupport", createHashMap]) getOrDefault [_side, createHashMap];
private _protected = _support getOrDefault ["protectedStock", 0];
private _spendable = (_supply - _protected) max 0;
private _personnel = _formation get "personnel";
private _reports = (_state get "reports") get _side;
if (_atTown) then {
    private _enemy = _formations get (_opponent + "_reserve");
    private _seen = if ((_enemy get "location") == "town") then {_enemy get "personnel"} else {0};
    _reports set [(count _reports - 1) max 0, [_clock, (_locations get "town") get "owner", _seen]];
};
private _report = if (_reports isEqualTo []) then {[-1, "", 0]} else {_reports select (count _reports - 1)};
_report params ["_observed", "_owner", "_opposition"];
private _action = "hold";
private _reason = "reserve in position";
private _destination = "";
private _cost = 0;
if ("engagement" in _formation) then {
    _reason = "reserve committed at Gravia";
} else {
    if (_supply < 40 || {_personnel < 16} || {_personnel < _opposition}) then {
        _reason = if (_supply < 40) then {"depot stock below 40"} else {"insufficient reserve strength"};
        if (_atTown) then {_action = "withdraw"; _destination = _depotId};
    } else {
        if (!_atTown) then {
            switch (true) do {
                case (_spendable < 40): {
                    _reason = format ["depot stock protected for %1", _support get "protectedFor"];
                };
                case (_observed < 0 || {_clock - _observed > 120}): {
                    _reason = "no current Gravia report";
                };
                case (_owner != _side || {_opposition > 0}): {
                    _action = if (_owner == _side) then {"reinforce"} else {"initiate"};
                    _reason = if (_owner == _side) then {"pressure reported at friendly town"} else {"reported hostile town within reserve strength"};
                    _destination = "town";
                    _cost = 40;
                };
                default {_reason = "friendly town reported clear"};
            };
        };
    };
};
private _orderId = "";
if (_destination != "") then {
    _orderId = format ["%1_%2_%3", _side, _action, _clock];
    if !([_state, _orderId, _id, _destination, _clock + 30] call DCAC_fnc_scheduleMove) then {
        throw format ["DCAC: could not assign %1", _orderId];
    };
    _depot set ["supply", _supply - _cost];
};
// Keep each order and each change in hold rationale. Suppress repeated identical holds.
private _assessment = [_action, _reason];
if (_orderId != "" || {_assessment isNotEqualTo (_formation getOrDefault ["lastAssessment", []])}) then {
    private _decision = createHashMapFromArray [
        ["clock", _clock], ["side", _side], ["formation", _id], ["action", _action],
        ["report", +_report], ["supply", _supply], ["personnel", _personnel],
        ["cost", _cost], ["reason", _reason], ["order", _orderId],
        ["policy", _support getOrDefault ["policy", "neutral"]], ["spendable", _spendable], ["protectedStock", _protected]
    ];
    (_state get "decisions") pushBack _decision;
    _formation set ["lastAssessment", _assessment];
    diag_log format ["[DCAC WM] campaign=%1 side=%2 t=%3 action=%4 reason=%5 report=%6 stock=%7 personnel=%8 cost=%9 order=%10",
        _state get "id", _side, _clock, _action, _reason, _report, _supply, _personnel, _cost, _orderId];
};
