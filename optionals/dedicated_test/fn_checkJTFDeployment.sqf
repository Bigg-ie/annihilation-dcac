// Each process uses the same disposable dedicated server profile.
isNil {
    private _state = DCAC_campaign;
    private _session = DCAC_session;
    private _runtime = DCAC_engagementRuntime;
    private _teams = _state get "jtfDeployments";
    private _orders = _state get "orders";
    private _formations = _state get "formations";
    private _ids = ["bradley", "aav"];
    private _clock = _state get "clock";
    private _check = {
        params ["_condition", "_label"];
        if (!_condition) then {throw _label};
    };
    [(_session get "slot") == "altis_alpha", "wrong JTF test slot"] call _check;

    if (_clock == 0) exitWith {
        [[_state, 77, "deploy", 0, "bradley"] call DCAC_fnc_commandOrder == "Take command before issuing an order",
            "unauthorized JTF deployment"] call _check;
        [_state, 77, "claim", 0, ""] call DCAC_fnc_commandOrder;
        {
            private _id = _x;
            private _order = "deploy_" + _id;
            [[_state, 77, "deploy", 1, _id] call DCAC_fnc_commandOrder == "Deployment accepted: " + _order,
                "JTF command rejected"] call _check;
            [[_state, 77, "deploy", 1, _id] call DCAC_fnc_commandOrder == "That team has already been assigned",
                "duplicate deployment accepted"] call _check;
            [(_teams get _id) get "stock" == 0, "equipment issue not recorded"] call _check;
        } forEach _ids;
        [_state, 15] call DCAC_fnc_tickFront;
        [_state, _runtime] call DCAC_fnc_updateJTF;
        private _tracks = ([_state, _runtime] call DCAC_fnc_commandSnapshot) select 1;
        private _jtfTracks = _tracks select {(_x select 0) in ["jtf_aav", "jtf_bradley"]};
        [count _jtfTracks == 2 && {(_jtfTracks findIf {(_x select 1) != "" ||
            {(_x select 2) find "Gravia in 15 s" < 0}}) < 0}, "two off-map team countdowns without world positions"] call _check;
        [count (_runtime get "jtfGroups") == 0, "premature deployment"] call _check;
        [[_state, _session] call DCAC_fnc_saveCampaignSlot, "in-transit save failed"] call _check;
        diag_log "[DCAC JTF TEST] PASS: two deployments saved en route";
    };

    private _inTransit = _clock == 15;
    [_inTransit || {_clock == 30}, "unexpected JTF checkpoint clock"] call _check;
    {
        private _order = _orders get ("deploy_" + _x);
        [(_order get "status") == (["completed", "pending"] select _inTransit) &&
            {(_order get "arrival") == 30} && {(_teams get _x) get "stock" == 0}, "order or issue ledger not restored"] call _check;
    } forEach _ids;

    if (_inTransit) then {
        [_state, 30] call DCAC_fnc_tickFront;
        [_state, _runtime] call DCAC_fnc_updateJTF;
    } else {
        [_state, _runtime] call DCAC_fnc_updateJTF;
    };
    private _groups = _runtime get "jtfGroups";
    [count _groups == 2, "JTF groups failed to materialize"] call _check;
    {
        _x params ["_id", "", "", "", "_hull"];
        private _order = _orders get ("deploy_" + _id);
        private _formation = _formations get ("jtf_" + _id);
        (_groups get _id) params ["_group", "_vehicles"];
        [(_order get "status") == "completed" && {(_formation get "location") == "town"} &&
            {(_formation get "activeOrder") == ""} && {(_teams get _id) get "stock" == 0},
            "arrival did not complete exactly once"] call _check;
        [count _vehicles == 1 && {typeOf (_vehicles select 0) == _hull}, "wrong delivered hull"] call _check;
        private _vehicle = _vehicles select 0;
        private _expectedCrew = [3, 2] select (!_inTransit && {_id == "bradley"});
        [count crew _vehicle == _expectedCrew && {!isNull driver _vehicle} &&
            {count units _group == 4 + _expectedCrew}, "missing crew or dismounts"] call _check;
        if (_inTransit && {_id == "bradley"}) then {
            _vehicle setFuel 0.65;
            deleteVehicle (gunner _vehicle);
            private _position = getPosATL _vehicle;
            _position set [0, (_position select 0) + 25];
            _vehicle setPosATL _position;
            private _vehiclesView = ([_state, _runtime] call DCAC_fnc_commandSnapshot) select 1;
            private _i = _vehiclesView findIf {(_x select 0) == "jtf_bradley"};
            [_i >= 0 && {((_vehiclesView select _i) select 1) isEqualTo netId _vehicle},
                "arrived formation references its replicated vehicle"] call _check;
        };
        if (!_inTransit && {_id == "bradley"}) then {
            [abs (fuel _vehicle - 0.65) < 0.02 && {isNull gunner _vehicle}, "fuel or lost gunner was not restored"] call _check;
        };
    } forEach ([_state] call DCAC_fnc_jtfTeams);
    private _identities = _ids apply {(_groups get _x) select 0};
    [_state, _runtime, true] call DCAC_fnc_updateJTF;
    [(_ids apply {(_groups get _x) select 0}) isEqualTo _identities, "repeat delivery spawned another group"] call _check;
    if (_inTransit) then {
        [[_state, _session] call DCAC_fnc_saveCampaignSlot, "delivered save failed"] call _check;
        diag_log "[DCAC JTF TEST] PASS: pending orders arrived once with their teams";
    } else {
        (_groups get "bradley") params ["_bradley", "_hulls"];
        private _hull = _hulls select 0;
        private _rally = getPosATL _hull;
        _rally set [0, (_rally select 0) + 60];
        {
            unassignVehicle _x;
            moveOut _x;
            private _position = +_rally;
            _position set [1, (_rally select 1) + _forEachIndex];
            _x setPosATL _position;
        } forEach units _bradley;
        private _tracks = ([_state, _runtime] call DCAC_fnc_commandSnapshot) select 1;
        private _bradleyTrack = _tracks select (_tracks findIf {(_x select 0) == "jtf_bradley"});
        private _objectId = _bradleyTrack select 1;
        [_objectId != "" && {_objectId != netId _hull} &&
            {_objectId in ((units _bradley) apply {netId _x})},
            "dismounted formation references its troops away from the empty hull"] call _check;
        diag_log "[DCAC TRACKING TEST] PASS: restored teams track their crewed vehicle or dismounted troops";
        diag_log "[DCAC JTF TEST] PASS: delivered teams and inventory restored once";
    };
};
