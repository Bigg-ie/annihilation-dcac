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
addMissionEventHandler ["Map", {
    params ["_opened"];
    if (!_opened) exitWith {};
    [] spawn {
        private _deadline = diag_tickTime + 2;
        waitUntil {uiSleep 0.05; !isNull findDisplay 12 || {diag_tickTime >= _deadline}};
        private _map = findDisplay 12 displayCtrl 51;
        if (isNull _map || {_map getVariable ["DCAC_drawInstalled", false]}) exitWith {};
        _map setVariable ["DCAC_drawInstalled", true];
        _map ctrlAddEventHandler ["Draw", {
            params ["_map"];
            if (isNil "DCAC_mapView" || {side group player != west}) exitWith {};
            DCAC_mapView params ["_reserve", "_reserveLabel", "_town", "_townLabel"];
            private _reserveScreen = _map ctrlMapWorldToScreen _reserve;
            private _townScreen = _map ctrlMapWorldToScreen _town;
            private _reserveAlign = "left";
            private _townAlign = "right";
            if (count _reserveScreen == 2 && {count _townScreen == 2} &&
                {(_reserveScreen select 0) > (_townScreen select 0)}) then {
                _reserveAlign = "right";
                _townAlign = "left";
            };
            if (count _reserveScreen == 2 && {count _townScreen == 2}
                && {abs ((_reserveScreen select 0) - (_townScreen select 0)) < 26 * pixelW}
                && {abs ((_reserveScreen select 1) - (_townScreen select 1)) < 22 * pixelH}) then {
                _reserveScreen set [1, (_reserveScreen select 1) - 12 * pixelH];
                _townScreen set [1, (_townScreen select 1) + 12 * pixelH];
                _reserve = _map ctrlMapScreenToWorld _reserveScreen;
                _town = _map ctrlMapScreenToWorld _townScreen;
            };
            _map drawIcon [getText (configFile >> "CfgMarkers" >> "mil_triangle" >> "icon"),
                [0.35, 0.65, 1, 1], _reserve, 22, 22, 0, _reserveLabel, 1, 0.033, "RobotoCondensed", _reserveAlign];
            _map drawIcon [getText (configFile >> "CfgMarkers" >> "mil_dot" >> "icon"),
                [1, 0.85, 0.35, 1], _town, 22, 22, 0, _townLabel, 1, 0.033, "RobotoCondensed", _townAlign];
        }];
    };
}];
