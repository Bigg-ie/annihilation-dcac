// Resolve a side's private reports using the #10 confidence and aging bands.
// Keep the contributing evidence in a stable order for decision replay.
params ["_sources", "_clock"];
private _sourceIds = keys _sources;
_sourceIds sort true;
private _band = 0;
private _latest = -1;
private _belief = "unknown";
private _evidence = [];
{
    private _report = _sources get _x;
    _report params ["_observed", "_confidence", "_status", "_delivered"];
    private _age = _clock - _observed;
    private _effective = _confidence - ([0, 1] select (_age > 60));
    _evidence pushBack [_x, +_report];
    if (_age >= 0 && {_age <= 120} && {_delivered <= _clock} && {_effective >= 2}) then {
        if (_effective > _band || {_effective == _band && {_observed > _latest}}) then {
            _belief = _status;
            _band = _effective;
            _latest = _observed;
        } else {
            if (_effective == _band && {_observed == _latest} && {_status != _belief}) then {_belief = "unknown"};
        };
    };
} forEach _sourceIds;
[_belief, _band, _latest, _evidence]
