// Run initialization and clock mutations without scheduled-script interleaving.
isNil {
    DCAC_campaign = ["altis_prototype"] call DCAC_fnc_newAltisFront;
    private _autonomous = (["DCAC_CommandMode", 1] call BIS_fnc_getParamValue) == 1;
    if (_autonomous) then {
        private _preset = ["DCAC_TheaterPreset", 0] call BIS_fnc_getParamValue;
        if (_preset in [1, 2]) then {
            private _eastProfile = ["afrf", "pla"] select (_preset - 1);
            [DCAC_campaign, "west", "us_joint", "us_joint"] call DCAC_fnc_initSupport;
            [DCAC_campaign, "east", _eastProfile, _eastProfile] call DCAC_fnc_initSupport;
        };
        if ((["DCAC_DistrictPlanner", 0] call BIS_fnc_getParamValue) == 1) then {
            [DCAC_campaign] call DCAC_fnc_initDistricts;
        };
        [DCAC_campaign] call DCAC_fnc_startWarMasters;
    } else {
        [DCAC_campaign, "redeploy_east", "east_reserve", "town", 30] call DCAC_fnc_scheduleMove;
    };

    private _locations = DCAC_campaign get "locations";
    {
        private _location = _locations get _x;
        private _marker = createMarker [format ["dcac_%1", _x], _location get "position"];
        _marker setMarkerTypeLocal "mil_dot";
        _marker setMarkerText (_location get "name");
    } forEach (keys _locations);
    DCAC_reserveMarkers = createHashMapFromArray [["east_reserve", "dcac_test_reserve"]];
    if (_autonomous) then {DCAC_reserveMarkers set ["west_reserve", "dcac_west_reserve"]};
    {
        private _formation = (DCAC_campaign get "formations") get _x;
        private _side = _formation get "side";
        private _reserve = createMarker [_y, (_locations get (_formation get "location")) get "position"];
        _reserve setMarkerTypeLocal "mil_triangle";
        _reserve setMarkerColorLocal (if (_side == "west") then {"ColorWEST"} else {"ColorEAST"});
        _reserve setMarkerText format ["Prototype observer: %1 reserve", _side];
    } forEach DCAC_reserveMarkers;
    createMarker ["respawn_west", [14530, 16780]];

    DCAC_lastSample = floor time;
    DCAC_wasOccupied = false;
    addMissionEventHandler ["EachFrame", {
        private _now = floor time;
        if (_now == DCAC_lastSample) exitWith {};
        private _elapsed = _now - DCAC_lastSample;
        DCAC_lastSample = _now;
        private _occupied = (allPlayers findIf {!(_x isKindOf "HeadlessClient_F")}) >= 0;
        if (_occupied && DCAC_wasOccupied && _elapsed > 0) then {
            private _target = (DCAC_campaign get "clock") + _elapsed;
            private _arrivals = [DCAC_campaign, _target] call DCAC_fnc_tickFront;
            {
                private _order = (DCAC_campaign get "orders") get _x;
                private _marker = DCAC_reserveMarkers getOrDefault [_order get "formation", ""];
                private _destination = (DCAC_campaign get "locations") get (_order get "destination");
                if (_marker != "") then {_marker setMarkerPos (_destination get "position")};
                diag_log format ["[DCAC] %1 completed at campaign second %2", _x, _order get "arrival"];
            } forEach _arrivals;
        };
        DCAC_wasOccupied = _occupied;
    }];
    diag_log "[DCAC] Altis campaign initialized";
};
