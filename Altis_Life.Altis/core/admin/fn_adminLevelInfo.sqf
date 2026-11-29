/*
    File: fn_adminLevelInfo.sqf

    Description:
    Shows a player's cop / medic level in the admin menu's Level panel
    (2935) and selects it in the dropdown (2936). Sent back by
    TON_fnc_adminSetLevel on the server.

    PARAMETERS:
        0: OBJECT - The player
        1: STRING - "cop" or "med"
        2: NUMBER - Level
*/
disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_side","cop",[""]],
    ["_level",0,[0]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!(life_admin_levelMode isEqualTo _side) || {!(_target isEqualTo life_admin_lvlTarget)}) exitWith {}; //Panel closed / changed / another player selected

private _display = findDisplay 2900;
if (isNull _display) exitWith {};

//Name built with text so names with < > & can't break the formatting
private _nameText = text (_target getVariable ["realname",name _target]);
_nameText setAttributes ["size","1.2","align","center","font","RobotoCondensedBold"];
private _label = localize (["STR_Admin_LevelLabelMed","STR_Admin_LevelLabelCop"] select (_side isEqualTo "cop"));

(_display displayCtrl 2935) ctrlSetStructuredText composeText [
    lineBreak, _nameText, lineBreak, lineBreak,
    parseText format ["<t align='center'><t color='#B5B5B5'>%1</t> <t color='#FFFFFF' font='RobotoCondensedBold'>%2</t></t>",_label,_level],
    lineBreak, lineBreak,
    parseText format ["<t align='center' size='0.8' color='#9A9A9A'>%1</t>",localize "STR_Admin_LevelNote"]
];

//Select their current level in the dropdown
private _combo = _display displayCtrl 2936;
for "_i" from 0 to (lbSize _combo - 1) do {
    if ((_combo lbValue _i) isEqualTo _level) exitWith {_combo lbSetCurSel _i;};
};
