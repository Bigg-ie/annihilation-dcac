// Discretionary stock after support protection and reservations. A planner
// reconsidering its own reservation can reuse that claim in the comparison.
params ["_state", "_side", ["_reuse", ""]];
private _depot = (_state get "locations") get (_side + "_depot");
private _support = (_state getOrDefault ["theaterSupport", createHashMap]) getOrDefault [_side, createHashMap];
private _available = (_depot get "supply") - (_support getOrDefault ["protectedStock", 0]);
{
    if (_x != _reuse) then {_available = _available - _y};
} forEach (_depot getOrDefault ["reservations", createHashMap]);
_available max 0
