// A side receives a dated report about its own support obligation. Keep the
// latest claim per source. An ambiguous same-source correction stays disputed
// until that source supplies a newer observation.
params ["_state", "_side", "_kind", "_source", "_observed", "_confidence", "_status"];
if !([_side, _kind, _source, _observed, _confidence, _status] isEqualTypeParams ["", 0, "", 0, 0, ""]) exitWith {false};
if !(_kind in [0,1,2,3] && {_source != ""} && {_confidence in [1,2,3]} &&
    {_observed >= 0 && {_observed <= (_state get "clock")} && {floor _observed == _observed}} &&
    {_status in ["needed", "resolved"]}) exitWith {false};
private _services = _state getOrDefault ["theaterSupport", createHashMap];
if !(_side in _services) exitWith {false};
private _sources = ((_services get _side) get "reports") select _kind;
private _old = _sources getOrDefault [_source, [-1, 0, ""]];
_old params ["_previousTime", "_previousConfidence", "_previousStatus"];
if (_observed < _previousTime) exitWith {false};
if (_observed == _previousTime && {_confidence < _previousConfidence}) exitWith {false};
if (_observed == _previousTime && {_confidence == _previousConfidence}) then {
    if (_status != _previousStatus) then {_status = "unknown"};
};
if ([_observed, _confidence, _status] isEqualTo [_previousTime, _previousConfidence, _previousStatus]) exitWith {false};
_sources set [_source, [_observed, _confidence, _status, _state get "clock"]];
true
