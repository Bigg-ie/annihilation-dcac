// Run initialization and clock mutations without scheduled-script interleaving.
isNil {
    private _mode = ["DCAC_CommandMode", 1] call BIS_fnc_getParamValue;
    private _terrain = worldName;
    private _isAltis = _terrain == "Altis";
    private _prefix = toLower _terrain;
    private _catalog = !_isAltis || {(["DCAC_SiteLayout", 0] call BIS_fnc_getParamValue) == 1};
    private _selection = ["DCAC_CampaignSlot", 0] call BIS_fnc_getParamValue;
    private _slot = ["", _prefix + "_alpha", _prefix + "_bravo"] param [_selection, ""];
    if (_slot != "" && {!isDedicated}) exitWith {
        diag_log "[DCAC SAVE] startup blocked: named slots require a dedicated server";
    };
    private _open = if (_slot == "") then {
        ["new", []]
    } else {
        [_slot, _mode, _terrain] call DCAC_fnc_loadCampaignSlot
    };
    _open params ["_status", "_checkpoint"];
    if !(_status in ["new", "loaded", "recovered"]) exitWith {
        diag_log format ["[DCAC SAVE] %1 startup blocked: %2", _slot, _status];
    };
    DCAC_campaign = if (_status == "new") then {
        [[_slot, _prefix + "_prototype"] select (_slot == ""), _terrain, _catalog] call DCAC_fnc_newFront
    } else {
        (_checkpoint select 3) call DCAC_fnc_copyCampaignData
    };
    private _jtfMode = ["DCAC_JTFDeployments", 0] call BIS_fnc_getParamValue;
    private _useJTF = "jtfDeployments" in DCAC_campaign ||
        {_status == "new" && {_isAltis} && {_mode == 2} && {_jtfMode in [1, 2]}};
    if (_status == "new") then {
        private _selection = ["DCAC_JTFClimate", 2] call BIS_fnc_getParamValue;
        private _climate = ["arid", "temperate", "", "arctic", "tropical"] param [_selection, ""];
        private _source = "override";
        if (_climate == "") then {
            (call DCAC_fnc_scanTerrainClimate) params ["_detected", "_surveySource"];
            _climate = _detected;
            _source = _surveySource;
            if (_climate == "") then {_climate = "undetermined"};
        };
        DCAC_campaign set ["terrainClimate", _climate];
        diag_log format ["[DCAC CLIMATE] campaign=%1 selected=%2 source=%3", DCAC_campaign get "id", _climate, _source];
        if (_useJTF) then {
            // Keep the original Altis finish if the survey has no winner.
            private _vehicleClimate = ["temperate", "arid"] select (_climate in ["arid", "undetermined"]);
            DCAC_campaign set ["jtfClimate", _vehicleClimate];
            DCAC_campaign set ["jtfRosterVersion", 2];
        };
    };
    private _teamSpecs = [DCAC_campaign] call DCAC_fnc_jtfTeams;
    if (_useJTF && {_teamSpecs findIf {
        _x params ["", "", "_faction", "_team", "_hull"];
        !(isClass (configFile >> "CfgGroups" >> "West" >> _faction >> "Mechanized" >> _team) &&
            {isClass (configFile >> "CfgVehicles" >> _hull)})
    } >= 0}) exitWith {
        DCAC_campaign = nil;
        diag_log "[DCAC SAVE] startup blocked: JTF reserve requires the matching JTF formations roster for the selected vehicle climate";
    };
    if (_useJTF && {_status == "new"}) then {
        private _teams = createHashMap;
        private _formations = DCAC_campaign get "formations";
        {
            _x params ["_id", "", "", "", "", "_personnel"];
            _teams set [_id, createHashMapFromArray [["stock", 1], ["order", ""], ["snapshot", []]]];
            _formations set ["jtf_" + _id, createHashMapFromArray [
                ["side", "west"], ["location", "west_depot"], ["personnel", _personnel], ["activeOrder", ""]
            ]];
        } forEach _teamSpecs;
        DCAC_campaign set ["jtfDeployments", _teams];
        if (_jtfMode == 2) then {DCAC_campaign set ["jtfLive", true]};
    };
    missionNamespace setVariable ["DCAC_jtfAvailable", _useJTF, true];
    private _layout = [_terrain, DCAC_campaign getOrDefault ["siteCatalog", false]] call DCAC_fnc_terrainLayout;
    if !("routes" in DCAC_campaign) then {DCAC_campaign set ["routes", _layout get "routes"]};
    private _points = _layout get "points";
    DCAC_session = createHashMapFromArray [
        ["slot", _slot], ["terrain", _terrain], ["mode", _mode], ["checkpoint", _checkpoint], ["occupied", false],
        ["dirty", _slot != "" && {_status == "new"}], ["retryAt", 0],
        ["checkpointAt", (DCAC_campaign get "clock") + 60]
    ];
    DCAC_engagementRuntime = createHashMap;
    if (_slot != "") then {
        private _town = (DCAC_campaign get "locations") get "town";
        diag_log format ["[DCAC SAVE] %1 %2 generation=%3 t=%4 owner=%5 stock=%6 pending=%7",
            _slot, _status, _checkpoint param [1, 0], DCAC_campaign get "clock",
            _town get "owner", _town get "supply", DCAC_campaign get "pendingMoves"];
    };
    private _commandEnabled = _mode == 2;
    DCAC_campaign set ["commandEnabled", _commandEnabled];
    DCAC_campaign set ["engagementEnabled", _mode == 3];
    if (_mode == 3) then {
        private _class = "B_Heli_Light_01_armed_F";
        private _origin = _points get "aircraftParking";
        private _parking = _origin findEmptyPosition [0, 100, _class];
        if (_parking isEqualTo []) then {_parking = _origin};
        DCAC_testAircraft = createVehicle [_class, _parking, [], 0, "NONE"];
        private _aircraftMarker = createMarker ["dcac_test_aircraft", getPosATL DCAC_testAircraft];
        _aircraftMarker setMarkerTypeLocal "mil_dot";
        _aircraftMarker setMarkerText "Test aircraft";
    };
    if (_status == "new") then {
        if (_mode != 0) then {
            if (_mode in [1, 2]) then {
                private _preset = ["DCAC_TheaterPreset", 0] call BIS_fnc_getParamValue;
                if (_preset in [1, 2]) then {
                    private _eastProfile = ["afrf", "pla"] select (_preset - 1);
                    [DCAC_campaign, "west", "us_joint", "us_joint"] call DCAC_fnc_initSupport;
                    [DCAC_campaign, "east", _eastProfile, _eastProfile] call DCAC_fnc_initSupport;
                };
                if (_isAltis && {(["DCAC_DistrictPlanner", 0] call BIS_fnc_getParamValue) == 1}) then {
                    [DCAC_campaign] call DCAC_fnc_initDistricts;
                };
            };
            // Leave the west reserve idle during the opening review in command mode.
            if (_commandEnabled) then {DCAC_campaign set ["commander", 0]};
            [DCAC_campaign] call DCAC_fnc_startWarMasters;
        } else {
            [DCAC_campaign, "redeploy_east", "east_reserve", "town", 30] call DCAC_fnc_scheduleMove;
        };
    };
    DCAC_campaign set ["commander", -1];

    private _locations = DCAC_campaign get "locations";
    {
        if (_commandEnabled && {_x == "town"}) then {continue};
        private _location = _locations get _x;
        private _marker = createMarker [format ["dcac_%1", _x], _location get "position"];
        _marker setMarkerTypeLocal "mil_dot";
        _marker setMarkerText (_location get "name");
    } forEach (keys _locations);
    DCAC_reserveMarkers = createHashMapFromArray [["east_reserve", "dcac_test_reserve"]];
    if (_mode == 1) then {DCAC_reserveMarkers set ["west_reserve", "dcac_west_reserve"]};
    if (_commandEnabled) then {
        DCAC_reserveMarkers = createHashMap;
        DCAC_commandViews = createHashMap;
        addMissionEventHandler ["HandleDisconnect", {
            params ["_unit", "_owner"];
            if ((DCAC_campaign getOrDefault ["commander", -1]) == _owner) then {
                [DCAC_campaign, _owner, "release", DCAC_campaign get "commandLease", ""] call DCAC_fnc_commandOrder;
            };
            false
        }];
    };
    {
        private _formation = (DCAC_campaign get "formations") get _x;
        private _side = _formation get "side";
        private _reserve = createMarker [_y, (_locations get (_formation get "location")) get "position"];
        _reserve setMarkerTypeLocal "mil_triangle";
        _reserve setMarkerColorLocal (if (_side == "west") then {"ColorWEST"} else {"ColorEAST"});
        _reserve setMarkerText format ["Prototype observer: %1 reserve", _side];
    } forEach DCAC_reserveMarkers;
    createMarker ["respawn_west", _points get "westRespawn"];

    DCAC_lastSample = floor time;
    addMissionEventHandler ["EachFrame", {
        private _now = floor time;
        if (_now == DCAC_lastSample) exitWith {};
        private _elapsed = _now - DCAC_lastSample;
        DCAC_lastSample = _now;
        private _humans = allPlayers select {!(_x isKindOf "HeadlessClient_F")};
        private _occupied = _humans isNotEqualTo [];
        private _observers = [];
        if (DCAC_campaign get "engagementEnabled") then {
            _observers = (_humans select {alive _x}) apply {
                private _vehicle = vehicle _x;
                [getPosASL _vehicle, _vehicle isKindOf "Air" && {!isTouchingGround _vehicle}]
            };
        };
        private _arrivals = [DCAC_campaign, DCAC_session, DCAC_engagementRuntime, _now, _elapsed, _occupied, _observers]
            call DCAC_fnc_sampleCampaign;
        {
            private _order = (DCAC_campaign get "orders") get _x;
            diag_log format ["[DCAC] %1 completed at campaign second %2", _x, _order get "arrival"];
        } forEach _arrivals;
        {
            private _formation = (DCAC_campaign get "formations") get _x;
            private _position = ([DCAC_campaign, _formation] call DCAC_fnc_formationTrack) select 0;
            private _alpha = [1, 0] select (_position isEqualTo []);
            if (markerAlpha _y != _alpha) then {_y setMarkerAlpha _alpha};
            if (_position isNotEqualTo [] && {(markerPos _y) distance2D _position > 0.5}) then {_y setMarkerPos _position};
        } forEach DCAC_reserveMarkers;
        if (DCAC_campaign get "commandEnabled") then {
            private _view = [DCAC_campaign, DCAC_engagementRuntime] call DCAC_fnc_commandSnapshot;
            private _owners = [];
            {
                private _owner = owner _x;
                if (_owner > 2 && {side group _x == west} && {!(_x isKindOf "HeadlessClient_F")}) then {
                    _owners pushBackUnique _owner;
                    if (_view isNotEqualTo (DCAC_commandViews getOrDefault [_owner, []])) then {
                        DCAC_commandViews set [_owner, _view];
                        ([""] + _view) remoteExecCall ["DCAC_fnc_showCommand", _owner];
                    };
                };
            } forEach allPlayers;
            {
                if !(_x in _owners) then {DCAC_commandViews deleteAt _x};
            } forEach (keys DCAC_commandViews);
        };
    }];
    diag_log format ["[DCAC] %1 campaign initialized", _terrain];
    diag_log format ["[DCAC] Mission mode=%1", _mode];
};
