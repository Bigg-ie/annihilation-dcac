params ["_state", "_runtime"];
private _engagement = _state get "engagement";
if ((_engagement get "mode") != "virtual") exitWith {};
private _units = createHashMap;
private _groups = createHashMap;
private _generation = (_engagement get "generation") + 1;
private _failed = false;
private _roster = _engagement get "roster";
private _ids = keys _roster;
_ids sort true;
{
    private _member = _roster get _x;
    if !(_member get "alive") then {continue};
    private _formationId = _member get "formation";
    if !(_formationId in _groups) then {
        private _side = if (_formationId == "west_reserve") then {west} else {east};
        _groups set [_formationId, createGroup _side];
    };
    private _group = _groups get _formationId;
    if (isNull _group) exitWith {_failed = true};
    private _class = _member get "class";
    if !(isClass (configFile >> "CfgVehicles" >> _class)) exitWith {_failed = true};
    private _position = _member get "position";
    private _unit = _group createUnit [_class, ASLToATL _position, [], 0, "CAN_COLLIDE"];
    if (isNull _unit) exitWith {_failed = true};
    _unit setDir (_member get "direction");
    _unit setPosASL _position;
    _unit setDamage (_member get "damage");
    _unit setVariable ["DCAC_engagementMember", [_state, _generation, _x]];
    _unit addEventHandler ["Killed", {
        params ["_unit"];
        (_unit getVariable "DCAC_engagementMember") call DCAC_fnc_recordEngagementLoss;
    }];
    _units set [_x, _unit];
} forEach _ids;
if (_failed) exitWith {
    {deleteVehicle _y} forEach _units;
    {if (!isNull _y) then {deleteGroup _y}} forEach _groups;
    diag_log "[DCAC ENGAGEMENT] spawn failed, retained virtual snapshot for retry";
};
_runtime set ["units", _units];
_runtime set ["groups", _groups];
_engagement set ["generation", _generation];
_engagement set ["approaching", false];
_engagement set ["mode", "live"];
diag_log format ["[DCAC ENGAGEMENT] %1 live generation=%2 t=%3 survivors=%4",
    _engagement get "id", _generation, _state get "clock", keys _units];
