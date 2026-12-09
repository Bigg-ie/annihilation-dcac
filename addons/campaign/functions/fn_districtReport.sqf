// Called by server-owned scenario events. A report updates one office's view.
params ["_state", "_side", "_district", "_source", "_observed", "_confidence", "_status"];
if !([_side, _district, _source, _observed, _confidence, _status] isEqualTypeParams ["","","",0,0,""]) exitWith {false};
private _offices = _state getOrDefault ["districtOffices", createHashMap];
if !(_side in _offices && {_status in ["available","unavailable"]}) exitWith {false};
private _reports = (_offices get _side) get "reports";
if !(_district in _reports) exitWith {false};
[_reports get _district,_source,_observed,_confidence,_status,_state get "clock"] call DCAC_fnc_recordClaim
