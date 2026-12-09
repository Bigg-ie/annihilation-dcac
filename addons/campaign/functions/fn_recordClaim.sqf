// Store one claim per source. The delivery time comes from the campaign clock.
params ["_sources", "_source", "_observed", "_confidence", "_status", "_delivered"];
if (_source == "" || {!(_confidence in [1,2,3])} ||
    {_observed < 0 || {_observed > _delivered} || {floor _observed != _observed}}) exitWith {false};
private _old = _sources getOrDefault [_source, [-1, 0, ""]];
_old params ["_previousTime", "_previousConfidence", "_previousStatus"];
if (_observed < _previousTime) exitWith {false};
if (_observed == _previousTime && {_confidence < _previousConfidence}) exitWith {false};
if (_observed == _previousTime && {_confidence == _previousConfidence}) then {
    if (_status != _previousStatus) then {_status = "unknown"};
};
if ([_observed, _confidence, _status] isEqualTo [_previousTime, _previousConfidence, _previousStatus]) exitWith {false};
_sources set [_source, [_observed, _confidence, _status, _delivered]];
true
