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

        // The prototype order is due at 30 active seconds. Leave the real
        // instance alone for longer than this and check both model and marker.
        uiSleep 35;
        if ((DCAC_campaign get "clock") != 0) then {throw "empty campaign clock advanced"};
        private _order = (DCAC_campaign get "orders") get "redeploy_east";
        if ((_order get "status") != "pending") then {throw "empty server completed the reserve order"};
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
