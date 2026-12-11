if (!isMultiplayer || {(["DCAC_CommandMode", 1] call BIS_fnc_getParamValue) != 2}) exitWith {};
DCAC_installCommandActions = {
    params ["_unit"];
    if (side group _unit != west || {_unit getVariable ["DCAC_commandActionsInstalled", false]}) exitWith {};
    _unit setVariable ["DCAC_commandActionsInstalled", true];
    {
        _x params ["_label", "_action", "_destination"];
        _unit addAction [_label, {
            params ["_unit", "_caller", "_id", "_request"];
            _request params ["_action", "_destination"];
            [_action, missionNamespace getVariable ["DCAC_clientLease", 0], _destination]
                remoteExecCall ["DCAC_fnc_requestCommand", 2];
            if (_action == "status") then {openMap true};
        }, [_action, _destination], 1.5, false, true, "",
            ["_this == _target", "_this == _target && {missionNamespace getVariable ['DCAC_jtfAvailable', false]}"] select (_action == "deploy")];
    } forEach [
        ["Open command map", "status", ""],
        ["Claim BLUFOR command", "claim", ""],
        ["Order reserve to Gravia", "move", "town"],
        ["Order reserve to West depot", "move", "west_depot"],
        ["Deploy Bradley team to Gravia", "deploy", "bradley"],
        ["Deploy Marine AAV team to Gravia", "deploy", "aav"],
        ["Return command to AI", "release", ""]
    ];
};
[player] call DCAC_installCommandActions;
addMissionEventHandler ["EntityRespawned", {
    params ["_unit"];
    if (_unit == player) then {[_unit] call DCAC_installCommandActions};
}];
DCAC_setNativeFriendlySuppressed = {
    params ["_suppressed"];
    if (_suppressed isEqualTo (missionNamespace getVariable ["DCAC_nativeFriendlySuppressed", false])) exitWith {};
    disableMapIndicators [_suppressed, false, false, false];
    DCAC_nativeFriendlySuppressed = _suppressed;
};
addMissionEventHandler ["Map", {
    params ["_opened"];
    if (!_opened) exitWith {[false] call DCAC_setNativeFriendlySuppressed};
    [] spawn {
        private _deadline = diag_tickTime + 2;
        waitUntil {uiSleep 0.05; !isNull findDisplay 12 || {diag_tickTime >= _deadline}};
        private _map = findDisplay 12 displayCtrl 51;
        if (isNull _map || {_map getVariable ["DCAC_drawInstalled", false]}) exitWith {};
        _map setVariable ["DCAC_drawInstalled", true];
        _map ctrlAddEventHandler ["Draw", {
            params ["_map"];
            if (isNil "DCAC_mapView" || {side group player != west}) exitWith {
                [false] call DCAC_setNativeFriendlySuppressed;
            };
            DCAC_mapView params ["_tracks", "_town", "_townLabel"];
            // Engine spotting supplies a second glyph for identified friendly vehicles.
            // Use the live command glyphs as the friendly layer while tracks are present.
            private _hasLiveTracks = (_tracks findIf {(_x select 1) != ""}) >= 0;
            [_hasLiveTracks] call DCAC_setNativeFriendlySuppressed;
            private _occupied = [];
            private _triangle = getText (configFile >> "CfgMarkers" >> "mil_triangle" >> "icon");
            private _friendlyColor = [0.35, 0.65, 1, 1];
            private _textOnly = "#(argb,8,8,3)color(0,0,0,0)";
            private _dot = getText (configFile >> "CfgMarkers" >> "mil_dot" >> "icon");
            private _townScreen = _map ctrlMapWorldToScreen _town;
            if (count _townScreen == 2) then {
                _occupied pushBack _townScreen;
                private _row = 0;
                {
                    _x params ["", "_objectId", "_label"];
                    if (_objectId != "") then {continue};
                    _row = _row + 1;
                    private _anchor = +_townScreen;
                    _anchor set [1, (_anchor select 1) + _row * 19 * pixelH];
                    _occupied pushBack _anchor;
                    _map drawIcon [_textOnly, [0.35, 0.65, 1, 1], _map ctrlMapScreenToWorld _anchor,
                        4, 4, 0, _label, 1, 0.033, "RobotoCondensed", "left"];
                } forEach _tracks;
            };
            {
                _x params ["", "_objectId", "_label"];
                if (_objectId == "") then {continue};
                private _object = objectFromNetId _objectId;
                if (isNull _object || {!alive _object}) then {continue};
                private _position = getPosVisual _object;
                private _icon = getText (configOf _object >> "icon");
                if (isText (configFile >> "CfgVehicleIcons" >> _icon)) then {
                    _icon = getText (configFile >> "CfgVehicleIcons" >> _icon);
                };
                if (_icon == "") then {_icon = _triangle};
                _map drawIcon [_icon, _friendlyColor, _position, 24, 24, getDirVisual _object];
                private _textPosition = _position;
                private _screen = _map ctrlMapWorldToScreen _position;
                if (count _screen == 2) then {
                    // Keep nearby labels on separate rows without changing campaign positions.
                    while {(_occupied findIf {
                        abs ((_x select 0) - (_screen select 0)) < 240 * pixelW &&
                        {abs ((_x select 1) - (_screen select 1)) < 18 * pixelH}
                    }) >= 0} do {
                        _screen set [1, (_screen select 1) + 19 * pixelH];
                    };
                    _occupied pushBack _screen;
                    _textPosition = _map ctrlMapScreenToWorld _screen;
                };
                _map drawIcon [_textOnly, _friendlyColor, _textPosition, 24, 24, 0, _label, 1, 0.033,
                    "RobotoCondensed", "right"];
            } forEach _tracks;
            _map drawIcon [_dot, [1, 0.85, 0.35, 1], _town, 22, 22, 0, _townLabel, 1, 0.033,
                "RobotoCondensed", "left"];
        }];
    };
}];
