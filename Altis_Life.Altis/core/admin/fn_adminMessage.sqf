#include "..\..\script_macros.hpp"
/*
    File: fn_adminMessage.sqf

    Description:
    The "Admin Message" panel, in the admin menu and the Super Admin Menu (admin_panels.hpp):
    a player dropdown, a message box and three buttons:
        Player Msg - to the picked player, like the cellphone's admin message
                     (hint + notification + the red ADMIN chat channel)
        Chat Msg   - to everyone, only as a line in the ADMIN chat channel
        Server Msg - to everyone, like the cellphone's admin message to all
                     (hint + notification + the ADMIN chat channel)
    Player / Server Msg go through TON_fnc_clientMessage (types 3 / 4), which shows
    the chat line in the ADMIN channel (life_fnc_adminChat).

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel
                    "player" / "chat" / "server" Send the typed message
*/
#define ADMIN_LEVEL 1
#define MAX_CHARS 400

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};
private _display = [] call life_fnc_adminDisplay;
if (isNull _display) exitWith {};
private _combo = _display displayCtrl 3032;
private _edit = _display displayCtrl 3034;

if (_mode isEqualTo "toggle") exitWith {
    if (life_admin_msgMode) exitWith {["info"] call life_fnc_adminSetPanel;};
    ["msg"] call life_fnc_adminSetPanel;

    //Every player, sorted by name; the one selected in the menu is picked
    private _target = [] call life_fnc_adminTarget;
    private _players = (allPlayers - entities "HeadlessClient_F") apply {[_x getVariable ["realname",name _x],_x]};
    _players sort true;
    lbClear _combo;
    {
        _x params ["_name","_unit"];
        private _side = switch (side _unit) do {case west: {"Cop"}; case civilian: {"Civ"}; case independent: {"Medic"}; default {"Unknown"};};
        private _index = _combo lbAdd format ["%1 - %2",_name,_side];
        _combo lbSetData [_index,getPlayerUID _unit];
        if (_unit isEqualTo _target) then {_combo lbSetCurSel _index;};
    } forEach _players;
    if (lbCurSel _combo < 0 && {lbSize _combo > 0}) then {_combo lbSetCurSel 0;};
    ctrlSetFocus _edit;
};

//Send
private _msg = ctrlText _edit;
while {(_msg select [0,1]) isEqualTo " "} do {_msg = _msg select [1];};
if (_msg isEqualTo "") exitWith {hint localize "STR_CELLMSG_EnterMSG";};
if (count _msg > MAX_CHARS) exitWith {hint localize "STR_CELLMSG_LIMITEXCEEDED";};
private _from = player getVariable ["realname",profileName];

switch (_mode) do {
    case "player": {
        if (lbCurSel _combo < 0) exitWith {hint localize "STR_CELLMSG_SelectPerson";};
        private _uid = _combo lbData (lbCurSel _combo);
        private _to = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
        if (isNull _to) exitWith {hint localize "STR_Admin_MsgOffline";};

        [_msg,_from,3] remoteExecCall ["TON_fnc_clientMessage",_to];
        hint format [localize "STR_CELLMSG_AdminToPerson",_to getVariable ["realname",name _to],_msg];
        ["Admin Message",_to,_msg] call life_fnc_adminLog;
        _edit ctrlSetText "";
    };

    case "chat": {
        [4,_msg] remoteExecCall ["life_fnc_broadcast",RCLIENT];
        hint format [localize "STR_Admin_MsgChatSent",_msg];
        ["Admin Chat Message","",_msg] call life_fnc_adminLog;
        _edit ctrlSetText "";
    };

    case "server": {
        [_msg,_from,4] remoteExecCall ["TON_fnc_clientMessage",-2];
        hint format [localize "STR_CELLMSG_AdminToAll",_msg];
        ["Admin Message To All","",_msg] call life_fnc_adminLog;
        _edit ctrlSetText "";
    };
};
