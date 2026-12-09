// A side receives a dated report about its own support obligation. Keep the
// latest claim per source. An ambiguous same-source correction stays disputed
// until that source supplies a newer observation.
params ["_state", "_side", "_kind", "_source", "_observed", "_confidence", "_status"];
if !([_side, _kind, _source, _observed, _confidence, _status] isEqualTypeParams ["", 0, "", 0, 0, ""]) exitWith {false};
if !(_kind in [0,1,2,3] && {_status in ["needed", "resolved"]}) exitWith {false};
private _services = _state getOrDefault ["theaterSupport", createHashMap];
if !(_side in _services) exitWith {false};
private _sources = ((_services get _side) get "reports") select _kind;
[_sources,_source,_observed,_confidence,_status,_state get "clock"] call DCAC_fnc_recordClaim
