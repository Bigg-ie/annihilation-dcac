if (!hasInterface || {!isRemoteExecuted} || {remoteExecutedOwner != 2}) exitWith {};
params ["_message", "_lease", "_friendly", "_assignment", "_town", "_report", ["_jtf", []]];
DCAC_clientLease = _lease;
if (_message != "") then {systemChat _message};
_report params ["_observed", "_owner", "_strength"];
private _label = format ["BLUFOR reserve | %1", ["Unassigned", _assignment] select (_assignment != "")];
if (_jtf isNotEqualTo []) then {_label = ([_label] + _jtf) joinString " | "};
DCAC_mapView = [_friendly, _label,
    _town, format ["Gravia report at t=%1 | owner %2 | opposition %3", _observed, _owner, _strength]];
