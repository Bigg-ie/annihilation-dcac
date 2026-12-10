// Open only the selected slot. Keep the checkpoint separate from the running state.
params ["_slot", "_mode", ["_terrain", "Altis"]];
private _key = "DCAC_slot_" + _slot;
private _saved = missionProfileNamespace getVariable [_key, []];
if (_saved isEqualTo []) exitWith {
    if (profileNamespace getVariable [_key, false]) exitWith {["recovery required", []]};
    ["new", []]
};
if !(_saved isEqualType []) exitWith {["recovery required", []]};
private _best = [];
private _blocked = 0;
private _rejected = false;
{
    if !(_x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType 0} &&
        {(_x select 1) isEqualType 0} && {(_x select 1) >= 1} &&
        {floor (_x select 1) == (_x select 1)}) then {_rejected = true; continue};
    _x params ["_format", "_generation"];
    if (_format != 1) then {_blocked = _blocked max _generation; continue};
    if !(_x isEqualTypeParams [0, 0, 0, createHashMap]) then {_rejected = true; continue};
    private _savedMode = _x select 2;
    private _state = _x select 3;
    private _schema = _state getOrDefault ["schemaVersion", 0];
    if (_schema isNotEqualTo 1) then {
        if (_schema isEqualType 0 && {_schema > 1}) then {_blocked = _blocked max _generation}
        else {_rejected = true};
        continue;
    };
    if !([_state, _slot, _savedMode, _terrain] call DCAC_fnc_validateCampaign) then {_rejected = true; continue};
    if (_generation > (_best param [1, 0])) then {_best = _x};
} forEach _saved;
if (_blocked > 0 && {_blocked >= (_best param [1, 0])}) exitWith {["unsupported version", []]};
if (_best isEqualTo []) exitWith {["recovery required", []]};
if ((_best select 2) != _mode) exitWith {["campaign mode mismatch", []]};
[["loaded", "recovered"] select _rejected, _best call DCAC_fnc_copyCampaignData]
