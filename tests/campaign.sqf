// Runs the actual campaign functions, independently of the game clock and editor.
DCAC_fnc_newAltisFront = compile preprocessFileLineNumbers "addons/campaign/functions/fn_newAltisFront.sqf";
DCAC_fnc_scheduleMove = compile preprocessFileLineNumbers "addons/campaign/functions/fn_scheduleMove.sqf";
DCAC_fnc_advanceCampaign = compile preprocessFileLineNumbers "addons/campaign/functions/fn_advanceCampaign.sqf";
DCAC_fnc_startWarMasters = compile preprocessFileLineNumbers "addons/campaign/functions/fn_startWarMasters.sqf";
DCAC_fnc_reviewSide = compile preprocessFileLineNumbers "addons/campaign/functions/fn_reviewSide.sqf";
DCAC_fnc_initSupport = compile preprocessFileLineNumbers "addons/campaign/functions/fn_initSupport.sqf";
DCAC_fnc_reviewSupport = compile preprocessFileLineNumbers "addons/campaign/functions/fn_reviewSupport.sqf";
DCAC_fnc_supportReport = compile preprocessFileLineNumbers "addons/campaign/functions/fn_supportReport.sqf";
DCAC_fnc_supportBelief = compile preprocessFileLineNumbers "addons/campaign/functions/fn_supportBelief.sqf";
DCAC_fnc_tickFront = compile preprocessFileLineNumbers "addons/campaign/functions/fn_tickFront.sqf";
private _passed = call compile preprocessFileLineNumbers "optionals/dedicated_test/fn_checkCampaign.sqf";
if (isNil "_passed" || {_passed isNotEqualTo true}) then {throw "Campaign suite did not complete"};
diag_log "DCAC PASS: campaign state and clock";
_passed = call compile preprocessFileLineNumbers "optionals/dedicated_test/fn_checkWarMasters.sqf";
if (isNil "_passed" || {_passed isNotEqualTo true}) then {throw "War Master suite did not complete"};
_passed = call compile preprocessFileLineNumbers "optionals/dedicated_test/fn_checkSupport.sqf";
if (isNil "_passed" || {_passed isNotEqualTo true}) then {throw "Theater support suite did not complete"};
