// Loaded only by the isolated server test profile. Read the live state; run
// movement tests on fresh records so the real empty-server clock stays observable.
if (!isDedicated) exitWith {};
[] spawn {
    try {
        private _deadline = diag_tickTime + 90;
        waitUntil {uiSleep 0.25; !isNil "DCAC_campaign" || {diag_tickTime >= _deadline}};
        if (isNil "DCAC_campaign") then {throw "campaign initialization timed out"};
        if (toLower worldName != "altis") then {throw "expected Altis"};
        if ((DCAC_campaign get "id") != "altis_prototype") then {throw "incorrect live campaign"};
        private _result = call DCAC_Test_fnc_checkCampaign;
        if (isNil "_result" || {_result isNotEqualTo true}) then {throw "campaign suite did not complete"};
        _result = call DCAC_Test_fnc_checkWarMasters;
        if (isNil "_result" || {_result isNotEqualTo true}) then {throw "War Master suite did not complete"};
        _result = call DCAC_Test_fnc_checkSupport;
        if (isNil "_result" || {_result isNotEqualTo true}) then {throw "support suite did not complete"};
        _result = call DCAC_Test_fnc_checkDistricts;
        if (isNil "_result" || {_result isNotEqualTo true}) then {throw "district suite did not complete"};
        _result = call DCAC_Test_fnc_checkReservations;
        if (isNil "_result" || {_result isNotEqualTo true}) then {throw "reservation suite did not complete"};
        private _preset = ["DCAC_TheaterPreset", 0] call BIS_fnc_getParamValue;
        if (_preset in [1, 2]) then {
            private _services = DCAC_campaign get "theaterSupport";
            private _eastJob = [1, 2] select (_preset - 1);
            if ((((_services get "west") get "transit") select 0) != 0 ||
                {(((_services get "east") get "transit") select 0) != _eastJob}) then {throw "live theater preset"};
            diag_log format ["[DCAC TEST] PASS: live theater preset %1", _preset];
        };
        private _opening = DCAC_campaign get "decisions";
        private _eastOrder = "";
        if ((["DCAC_DistrictPlanner", 0] call BIS_fnc_getParamValue) == 1) then {
            private _offices = DCAC_campaign get "districtOffices";
            private _expected = [[],["alternatives","continuity"],["alternatives","shared"]] select _preset;
            {
                private _office = _offices get _x;
                if (_expected isNotEqualTo [] && {(_office get "intent") != (_expected select _forEachIndex)}) then {throw "incorrect live plan"};
                if ((_office get "order") == "") then {throw "missing live district order"};
            } forEach ["west","east"];
            _eastOrder = (_offices get "east") get "order";
            diag_log "[DCAC TEST] PASS: live district mandates";
        } else {
            if (count _opening != 2 || {((_opening select 0) get "action") != "initiate"} ||
                {((_opening select 1) get "action") != "reinforce"}) then {throw "live War Masters did not initialize"};
            _eastOrder = (_opening select 1) get "order";
        };

        // The prototype order is due at 30 active seconds. Leave the real
        // instance alone for longer than this and check both model and marker.
        uiSleep 35;
        if ((DCAC_campaign get "clock") != 0) then {throw "empty campaign clock advanced"};
        private _order = (DCAC_campaign get "orders") get _eastOrder;
        private _districtMode = "districtOffices" in DCAC_campaign;
        if ((_order get "status") != (["pending","reserved"] select _districtMode)) then {throw "order progressed on empty server"};
        if (_districtMode && {(DCAC_campaign get "pendingMoves") isNotEqualTo []}) then {throw "empty server dispatched a district order"};
        private _depot = (DCAC_campaign get "locations") get "east_depot";
        if (markerType "dcac_test_reserve" != "mil_triangle" ||
            {(markerPos "dcac_test_reserve") distance2D (_depot get "position") > 1}) then {
            throw "reserve marker missing or moved away from depot";
        };
        diag_log "[DCAC TEST] PASS: dedicated Altis startup, campaign suite and empty-server stasis";
    } catch {
        diag_log format ["[DCAC TEST] FAIL: %1", _exception];
    };
};
