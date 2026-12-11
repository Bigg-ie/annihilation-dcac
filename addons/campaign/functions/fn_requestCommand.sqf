if (!isServer || {isNil "DCAC_campaign"} || {!isRemoteExecuted} ||
    {!(DCAC_campaign getOrDefault ["commandEnabled", false])}) exitWith {};
params [["_action", "", [""]], ["_lease", -1, [0]], ["_destination", "", [""]]];
private _sender = remoteExecutedOwner;
if (_sender <= 2 || {allPlayers findIf {owner _x == _sender && {side group _x == west} &&
    {!(_x isKindOf "HeadlessClient_F")}} < 0}) exitWith {};
private _message = [DCAC_campaign, _sender, _action, _lease, _destination] call DCAC_fnc_commandOrder;
([_message] + ([DCAC_campaign, DCAC_engagementRuntime] call DCAC_fnc_commandSnapshot))
    remoteExecCall ["DCAC_fnc_showCommand", _sender];
