// Counts are land cells, so an island's sea area cannot dominate the result.
params ["_counts", "_land"];
private _ranked = ["arctic", "arid", "temperate", "tropical"] apply {[_counts getOrDefault [_x, 0], _x]};
_ranked sort false;
(_ranked select 0) params ["_best", "_choice"];
private _next = (_ranked select 1) select 0;
private _known = 0;
{_known = _known + (_x select 0)} forEach _ranked;
if (_land < 12 || {_known < (12 max (_land * 0.35))}) exitWith {""};
if (_best >= _known * 0.55 && {_best - _next >= _known * 0.12}) exitWith {_choice};
""
