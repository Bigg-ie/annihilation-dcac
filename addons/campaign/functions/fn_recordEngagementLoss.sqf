// Generation and alive status make callbacks and snapshot reconciliation idempotent.
params ["_state", "_generation", "_id"];
private _engagement = _state get "engagement";
if ((_engagement get "mode") != "live" || {(_engagement get "generation") != _generation}) exitWith {};
private _roster = _engagement get "roster";
if !(_id in _roster) exitWith {};
private _member = _roster get _id;
if !(_member get "alive") exitWith {};
_member set ["alive", false];
_member set ["damage", 1];
private _formation = (_state get "formations") get (_member get "formation");
_formation set ["personnel", (_formation get "personnel") - 1];
diag_log format ["[DCAC ENGAGEMENT] %1 generation=%2 t=%3 casualty=%4 personnel=%5",
    _engagement get "id", _generation, _state get "clock", _id, _formation get "personnel"];
