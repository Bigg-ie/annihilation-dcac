// Run initialization and clock mutations without scheduled-script interleaving.
isNil {
    DCAC_campaign = ["altis_prototype"] call DCAC_fnc_newAltisFront;
    [DCAC_campaign, "redeploy_east", "east_reserve", "town", 30] call DCAC_fnc_scheduleMove;

    private _locations = DCAC_campaign get "locations";
    {
        private _location = _locations get _x;
        private _marker = createMarker [format ["dcac_%1", _x], _location get "position"];
        _marker setMarkerTypeLocal "mil_dot";
        _marker setMarkerText (_location get "name");
    } forEach (keys _locations);
    private _reserve = createMarker ["dcac_test_reserve", (_locations get "east_depot") get "position"];
    _reserve setMarkerTypeLocal "mil_triangle";
    _reserve setMarkerColorLocal "ColorEAST";
    _reserve setMarkerText "Prototype observer: east reserve";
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
            private _arrivals = [DCAC_campaign, _target] call DCAC_fnc_advanceCampaign;
            if ("redeploy_east" in _arrivals) then {
                private _town = (DCAC_campaign get "locations") get "town";
                "dcac_test_reserve" setMarkerPos (_town get "position");
                diag_log format ["[DCAC] redeploy_east completed at campaign second %1", _target];
            };
        };
        DCAC_wasOccupied = _occupied;
    }];
    diag_log "[DCAC] Altis campaign initialized";
};
