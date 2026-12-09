// Runs the actual campaign functions, independently of the game clock and editor.
DCAC_fnc_newAltisFront = compile preprocessFileLineNumbers "addons/campaign/functions/fn_newAltisFront.sqf";
DCAC_fnc_scheduleMove = compile preprocessFileLineNumbers "addons/campaign/functions/fn_scheduleMove.sqf";
DCAC_fnc_advanceCampaign = compile preprocessFileLineNumbers "addons/campaign/functions/fn_advanceCampaign.sqf";
private _passed = call compile preprocessFileLineNumbers "optionals/dedicated_test/fn_checkCampaign.sqf";
if (isNil "_passed" || {_passed isNotEqualTo true}) then {throw "Campaign suite did not complete"};
diag_log "DCAC PASS: campaign state and clock";
