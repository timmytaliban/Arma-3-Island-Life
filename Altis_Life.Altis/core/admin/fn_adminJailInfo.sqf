/*
    File: fn_adminJailInfo.sqf

    Description:
    Receives a player's jail status from the server (TON_fnc_adminJailStatus) and
    shows it in the Jail panel (fn_adminJail.sqf "showStatus"). Only accepted from
    the server.

    PARAMETERS:
        0: STRING - UID
        1: BOOL   - In a police jail (saved "arrested")
        2: ARRAY  - Admin jail [seconds left, reason, admin name], or [] if not
*/
params [["_uid","",[""]],["_police",false,[false]],["_adminJail",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
life_admin_jailStatus = [_uid,_police,_adminJail];
if (life_admin_jailMode) then {["showStatus"] call life_fnc_adminJail;};
