/*
    File: fn_killFeedKiller.sqf

    Description:
    Runs on a player who killed another player (sent by TON_fnc_killFeed, so only
    accepted from the server): "You killed: Name" in green above the HUD.

    PARAMETERS:
        0: STRING - The victim's name
*/
params [["_victim","",[""]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
[format [localize "STR_KillFeed_YouKilled",_victim],[0.3,1,0.35,1],4] call life_fnc_hudMessage;
