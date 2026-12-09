// Pure selector. Receives a side view and scenario plans, with no access to live formations.
params ["_plans", "_reports", "_credits", "_quotes", "_available", "_clock", "_policy", "_priority", "_incumbent", ["_position", ""], ["_reservedObjective", ""]];
if (count _credits >= 2) exitWith {["complete", "", [], "mandate achieved", []]};
private _beliefs = createHashMap;
{_beliefs set [_x, [_y, _clock] call DCAC_fnc_supportBelief]} forEach _reports;
private _bestId = "";
private _bestKey = [];
private _bestNext = "";
private _bestAllowed = [];
private _alternatives = [];
private _retained = [];
private _orderedPlans = +_plans;
_orderedPlans sort true;
private _usable = {
    params ["_district"];
    _district in _credits || {((_beliefs getOrDefault [_district, ["unknown"]]) select 0) == "available"}
};
{
    _x params ["_id", "_first", "_successors", "_linked"];
    private _branches = [];
    private _reason = "first district unavailable";
    if ([_first] call _usable) then {
        _reason = "no affordable, reported successor";
        private _firstCost = [(_quotes get _first), 0] select (_first in _credits || {_first == _position});
        if (count _credits == 1 && {!(_first in _credits)}) then {
            // An existing district from another plan counts toward the common mandate.
            _reason = "remaining district exceeds budget";
            if (_firstCost <= _available) then {_branches pushBack [_firstCost, ""]};
        } else {
            {
                private _secondCost = [(_quotes get _x), 0] select (_first in _credits && {_x == _position});
                private _cost = _firstCost + _secondCost;
                if (_cost <= _available && {[_x] call _usable}) then {_branches pushBack [_cost, _x]};
            } forEach _successors;
        };
    };
    _branches sort true;
    private _allowed = (_branches apply {_x select 1}) - [""];
    private _score = -1;
    private _next = "";
    if (_branches isNotEqualTo []) then {
        _reason = "eligible";
        _next = if (_first in _credits) then {_allowed select 0} else {_first};
        private _preference = switch (_policy) do {
            case "us_joint": {(count _allowed - 1) max 0};
            case "afrf": {[0,1] select (_first == _priority)};
            case "pla": {[0,1] select _linked};
            default {0};
        };
        // An established mandate can be continued independently. A linked milestone
        // earns continuity only in the absence of an equally feasible independent plan.
        _score = 4 * _preference;
        if (_policy == "afrf" && {_preference > 0} && {!_linked}) then {_score = _score + 1};
        if (_id == _incumbent && {_reservedObjective != ""} &&
            {_next == _reservedObjective || {_first in _credits && {_reservedObjective in _allowed}}}) then {
            _retained = [_id, _reservedObjective, _allowed, _score];
        };
        private _key = [_score, [0,1] select (_id == _incumbent), -((_branches select 0) select 0)];
        private _wins = _bestKey isEqualTo [];
        if (!_wins) then {
            for "_i" from 0 to 2 do {
                if ((_key select _i) != (_bestKey select _i)) exitWith {_wins = (_key select _i) > (_bestKey select _i)};
            };
        };
        if (_wins) then {
            _bestKey = _key;
            _bestId = _id;
            _bestNext = _next;
            _bestAllowed = +_allowed;
        };
    };
    _alternatives pushBack [_id, _reason, _score, _next, _branches];
} forEach _orderedPlans;
if (_bestId == "") exitWith {["hold", "", [], "no feasible district plan", _alternatives]};
if (_retained isNotEqualTo [] && {(_bestKey select 0) < (_retained select 3) + 3}) exitWith {
    [_retained select 0, _retained select 1, _retained select 2, "retain eligible reservation", _alternatives]
};
[_bestId, _bestNext, _bestAllowed, "selected", _alternatives]
