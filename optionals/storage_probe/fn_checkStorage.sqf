// Disposable dedicated-server probe. No production save keys are used.
if (!isDedicated) exitWith {};
[] spawn {
    try {
        private _deadline = diag_tickTime + 90;
        waitUntil {uiSleep 0.25; !isNil "DCAC_campaign" || {diag_tickTime >= _deadline}};
        if (isNil "DCAC_campaign" || {worldName != "Altis"}) then {throw "Altis did not initialize"};
        private _namespaces = [profileNamespace, missionProfileNamespace];
        private _labels = ["profile", "mission"];
        private _key = "DCAC_storage_probe";
        // [format, version, generation, campaign ID, data-only state].
        private _check = {
            params ["_record", "_slot"];
            if !(_record isEqualTypeParams ["", 0, 0, "", createHashMap]) exitWith {"malformed"};
            _record params ["_format", "_version", "_generation", "_campaignId", "_state"];
            if (_format != "DCAC" || {_generation < 1} || {_campaignId != _slot}) exitWith {"malformed"};
            if (_version != 1) exitWith {"unsupported"};
            if ((_state getOrDefault ["schemaVersion", 0]) != 1) exitWith {"unsupported"};
            if ((_state getOrDefault ["terrain", ""]) != "Altis" ||
                {(_state getOrDefault ["id", ""]) != _slot} ||
                {!("orders" in _state)} || {!("locations" in _state)} ||
                {!("formations" in _state)} || {!("pendingMoves" in _state)}) exitWith {"malformed"};
            "valid"
        };

        if ((profileNamespace getVariable [_key, []]) isEqualTo []) exitWith {
            if ((missionProfileNamespace getVariable [_key, []]) isNotEqualTo []) then {throw "test profile was not empty"};
            private _state = ["storage_alpha"] call DCAC_fnc_newAltisFront;
            [_state, "probe_move", "west_reserve", "town", 30] call DCAC_fnc_scheduleMove;
            [_state, 12] call DCAC_fnc_advanceCampaign;
            ((_state get "locations") get "town") set ["supply", 73];
            private _other = ["storage_bravo"] call DCAC_fnc_newAltisFront;
            private _alpha = ["DCAC", 1, 2, "storage_alpha", _state];
            private _bravo = ["DCAC", 1, 1, "storage_bravo", _other];
            private _older = ["DCAC", 1, 1, "storage_alpha", ["storage_alpha"] call DCAC_fnc_newAltisFront];
            private _future = ["DCAC", 99, 3, "storage_alpha", _state];
            private _bad = ["DCAC", 1, 4, "storage_alpha"];
            private _before = diag_tickTime;
            {
                _x setVariable [_key, [_alpha, _older, _bravo, _future, _bad]];
            } forEach _namespaces;
            saveProfileNamespace;
            private _profileMs = (diag_tickTime - _before) * 1000;
            _before = diag_tickTime;
            if (!saveMissionProfileNamespace) then {throw "mission profile flush failed"};
            diag_log format ["[DCAC STORAGE] flushed profileMs=%1 missionMs=%2", _profileMs, (diag_tickTime - _before) * 1000];

            // Stage a complete successor in RAM, then let the harness kill the
            // process before a save command or orderly shutdown can flush it.
            private _unflushed = ["storage_alpha"] call DCAC_fnc_newAltisFront;
            [_unflushed, 99] call DCAC_fnc_advanceCampaign;
            {
                _x setVariable [_key, [["DCAC", 1, 5, "storage_alpha", _unflushed], _older, _bravo, _future, _bad]];
            } forEach _namespaces;
            diag_log "[DCAC STORAGE] STAGED: generation 5 unflushed; terminate test server";
        };

        if ((missionProfileNamespace getVariable [_key, []]) isEqualTo []) exitWith {
            diag_log "[DCAC STORAGE] DETECTED: mission checkpoint unavailable with profile checkpoint present";
        };

        {
            private _label = _labels select _forEachIndex;
            private _records = _x getVariable [_key, []];
            if (count _records != 5) then {throw format ["%1 did not reload five records", _label]};
            private _alpha = [];
            private _bravo = [];
            private _malformed = false;
            private _unsupported = false;
            {
                private _slot = "storage_alpha";
                if ((_x param [3, "", [""]]) == "storage_bravo") then {_slot = "storage_bravo"};
                switch ([_x, _slot] call _check) do {
                    case "malformed": {_malformed = _malformed || {(_x param [2, 0, [0]]) == 4}};
                    case "unsupported": {_unsupported = _unsupported || {(_x select 1) == 99}};
                    case "valid": {
                        if (_slot == "storage_alpha") then {
                            if ((_x select 2) > (_alpha param [2, 0])) then {_alpha = _x};
                        } else {
                            _bravo = _x;
                        };
                    };
                };
            } forEach _records;
            if (!_malformed || {!_unsupported} || {_alpha isEqualTo []} || {_bravo isEqualTo []} ||
                {([_bravo, "storage_alpha"] call _check) != "malformed"}) then {
                throw format ["%1 failed checkpoint validation", _label];
            };
            private _state = _alpha select 4;
            private _other = _bravo select 4;
            private _order = (_state get "orders") get "probe_move";
            private _west = (_state get "formations") get "west_reserve";
            if ((_alpha select 2) != 2 || {(_state get "clock") != 12} ||
                {(_order get "arrival") - (_state get "clock") != 18} ||
                {(_west get "activeOrder") != "probe_move"} ||
                {(((_state get "locations") get "town") get "supply") != 73} ||
                {(_other get "clock") != 0} ||
                {(((_other get "locations") get "town") get "supply") != 80}) then {
                throw format ["%1 checkpoint or slot isolation mismatch", _label];
            };
            if (([_state, 30] call DCAC_fnc_advanceCampaign) isNotEqualTo ["probe_move"] ||
                {([_state, 31] call DCAC_fnc_advanceCampaign) isNotEqualTo []}) then {
                throw format ["%1 recovered order did not finish exactly once", _label];
            };
            diag_log format ["[DCAC STORAGE] PASS: %1 recovered generation 2; rejected malformed 4 and future version 99; slot isolation and order replay passed", _label];
        } forEach _namespaces;
        diag_log "[DCAC STORAGE] PASS: native profile restart";
    } catch {
        diag_log format ["[DCAC STORAGE] FAIL: %1", _exception];
    };
};
