params ["_state", "_runtime", "_reason"];
private _engagement = _state get "engagement";
if ((_engagement get "mode") != "live") exitWith {};
private _roster = _engagement get "roster";
private _units = _runtime get "units";
private _positions = [];
{
    if (alive _y) then {
        private _member = _roster get _x;
        private _position = getPosASL _y;
        _member set ["position", _position];
        _member set ["direction", getDir _y];
        _member set ["damage", damage _y];
        _positions pushBack [_x, _position];
    } else {
        [_state, _engagement get "generation", _x] call DCAC_fnc_recordEngagementLoss;
    };
} forEach _units;
_engagement set ["mode", "virtual"];
_engagement deleteAt "retireAt";
if (_reason == "resolved") then {
    _engagement set ["mode", "resolved"];
    private _formations = _state get "formations";
    {(_formations get _x) deleteAt "engagement"} forEach (_engagement get "formations");
};
{deleteVehicle _y} forEach _units;
{deleteGroup _y} forEach (_runtime get "groups");
_runtime deleteAt "units";
_runtime deleteAt "groups";
diag_log format ["[DCAC ENGAGEMENT] %1 %2 generation=%3 t=%4 reason=%5 positionsASL=%6",
    _engagement get "id", _engagement get "mode", _engagement get "generation",
    _state get "clock", _reason, _positions];
