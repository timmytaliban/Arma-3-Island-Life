/*
    File: fn_adminBlacklistInfo.sqf

    Description:
    Shows a player's BLUFOR blacklist status in the admin menu's Blacklist
    panel (2923): their name, then "Blacklisted: Yes" (red) or "No" (green).
    Sent back by TON_fnc_adminBlacklist on the server.

    PARAMETERS:
        0: OBJECT - The player
        1: BOOL   - Blacklisted
*/
disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_blacklisted",false,[false]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!life_admin_blacklistMode || {!(_target isEqualTo life_admin_blTarget)}) exitWith {}; //Panel closed / another player selected

private _display = findDisplay 2900;
if (isNull _display) exitWith {};

private _name = _target getVariable ["realname",name _target];
private _status = if (_blacklisted) then {
    format ["<t color='#FF3B3B'>%1</t>",localize "STR_Global_Yes"]
} else {
    format ["<t color='#3BFF5C'>%1</t>",localize "STR_Global_No"]
};

//Name built with text so names with < > & can't break the formatting
private _nameText = text _name;
_nameText setAttributes ["size","1.2","align","center","font","RobotoCondensedBold"];

(_display displayCtrl 2923) ctrlSetStructuredText composeText [
    lineBreak, _nameText, lineBreak, lineBreak,
    parseText format ["<t align='center'><t color='#B5B5B5'>%1</t> %2</t>",localize "STR_Admin_BlacklistStatus",_status]
];
