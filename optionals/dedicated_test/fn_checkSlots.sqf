// The harness boots Alpha, Bravo, then each again under the same profile.
private _require = {
    params ["_ok", "_label"];
    if (!_ok) then {throw format ["Campaign slots: %1", _label]};
};
private _session = DCAC_session;
private _deadline = diag_tickTime + 20;
waitUntil {uiSleep 0.1; (_session get "checkpoint") isNotEqualTo [] || {diag_tickTime >= _deadline}};
[(_session get "checkpoint") isNotEqualTo [], "initial checkpoint flush"] call _require;
private _slot = _session get "slot";
private _generation = (_session get "checkpoint") select 1;
private _state = DCAC_campaign;
private _town = (_state get "locations") get "town";
private _sample = {
    params ["_now", "_elapsed", "_occupied"];
    [_state, _session, DCAC_engagementRuntime, _now, _elapsed, _occupied, []] call DCAC_fnc_sampleCampaign
};
if (_slot == "altis_bravo") exitWith {
    [(_town get "owner") == "east" && {(_town get "supply") == 80} &&
        {(_state get "clock") == 0} && {(_state get "pendingMoves") isEqualTo ["redeploy_east"]} &&
        {_generation == 1}, "Bravo remained at its opening state"] call _require;
    diag_log "[DCAC SLOT TEST] PASS: Bravo opening state isolated";
    true
};
if (_generation == 1) exitWith {
    private _clock = -1;
    isNil {
        _town set ["owner", "west"];
        _town set ["supply", 73];
        [100, 100, true] call _sample;
        _clock = _state get "clock";
        [112, 12, true] call _sample;
        [113, 1, false] call _sample;
    };
    [_clock == 0 && {(_state get "clock") == 12} &&
        {((_session get "checkpoint") select 1) == 2}, "last departure checkpoints at t=12"] call _require;
    diag_log "[DCAC SLOT TEST] PASS: Alpha departure saved ownership, stock and pending order";
    true
};

uiSleep 20;
private _order = (_state get "orders") get "redeploy_east";
[(_town get "owner") == "west" && {(_town get "supply") == 73} &&
    {(_state get "clock") == 12} && {(_order get "status") == "pending"} &&
    {(_order get "arrival") == 30}, "Alpha loaded and did not advance even after 20 seconds empty"] call _require;
private _first = [];
private _early = [];
private _due = [];
private _late = [];
isNil {
    _first = [200, 87, true] call _sample;
    _early = [217, 17, true] call _sample;
    _due = [218, 1, true] call _sample;
    _late = [219, 1, true] call _sample;
    _session set ["occupied", false];
    _session set ["dirty", false];
};
[_first isEqualTo [] && {_early isEqualTo []} && {_due isEqualTo ["redeploy_east"]} &&
    {_late isEqualTo []} && {(_state get "clock") == 31}, "restored order completed once at t=30"] call _require;
private _key = "DCAC_slot_altis_alpha";
private _stored = missionProfileNamespace getVariable [_key, []];
private _latest = (_stored select 0) call DCAC_fnc_copyCampaignData;
private _bad = _latest call DCAC_fnc_copyCampaignData;
(_bad select 3) set ["pendingMoves", ["missing_order"]];
missionProfileNamespace setVariable [_key, [_bad, _stored select 1]];
private _fallback = ["altis_alpha", 0] call DCAC_fnc_loadCampaignSlot;
_latest set [0, 99];
missionProfileNamespace setVariable [_key, [_latest, _stored select 1]];
private _future = ["altis_alpha", 0] call DCAC_fnc_loadCampaignSlot;
missionProfileNamespace setVariable [_key, nil];
private _missing = ["altis_alpha", 0] call DCAC_fnc_loadCampaignSlot;
missionProfileNamespace setVariable [_key, _stored];
private _wrongMode = ["altis_alpha", 1] call DCAC_fnc_loadCampaignSlot;
[(_fallback select 0) == "recovered" && {((_fallback select 1) select 1) == 1} &&
    {(_future select 0) == "unsupported version"} &&
    {(_missing select 0) == "recovery required"} &&
    {(_wrongMode select 0) == "campaign mode mismatch"} &&
    {(((_stored select 0) select 3) get "clock") == 12}, "recovery, version protection and detached checkpoint"] call _require;
diag_log "[DCAC SLOT TEST] PASS: Alpha restart, stasis, 18-second deadline, fallback and future-version protection";
true
