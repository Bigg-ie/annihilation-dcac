if (!hasInterface || {!isRemoteExecuted} || {remoteExecutedOwner != 2}) exitWith {};
params ["_message", "_lease", "_friendly", "_assignment", "_town", "_report"];
DCAC_clientLease = _lease;
if (_message != "") then {systemChat _message};
_report params ["_observed", "_owner", "_strength"];
DCAC_mapView = [_friendly, format ["BLUFOR reserve | %1", ["Unassigned", _assignment] select (_assignment != "")],
    _town, format ["Gravia report at t=%1 | owner %2 | opposition %3", _observed, _owner, _strength]];
