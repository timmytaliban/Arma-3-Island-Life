#include "..\..\script_macros.hpp"
/*
    File: fn_adminJail.sqf

    Description:
    The admin menu's Jail panel (also in the Super Admin Menu), for the selected player:
      - Status: in a police jail or not, and in an admin jail or not (time left,
        reason, which admin). From the server (TON_fnc_adminJailStatus).
      - Jail: jails them for the minutes typed, with a reason they're shown. Held at
        the jail until the time is up (leaving / a restart doesn't end it). Unlike a
        police arrest nothing is taken from them and their wanted record isn't touched.
        Needs them online (TON_fnc_adminJail -> fn_adminJailReceive.sqf).
      - Release: out of a police jail (wanted record unchanged).
      - Unjail: out of an admin jail.
    Release / Unjail work for offline players too in the Super Admin Menu.
    Every action asks to confirm and is logged.

    PARAMETERS:
        0: STRING - "toggle"     Open / close the panel
                    "select"     Player selection changed: show who's selected, load their status
                    "showStatus" Draw life_admin_jailStatus (fn_adminJailInfo.sqf)
                    "jail" / "release" / "unjail"  (must be spawned: confirm)
*/
#define MIN_ADMIN_LEVEL 1
#define MAX_MINUTES 1440

disableSerialization;
params [["_mode","",[""]]];

private _display = [] call life_fnc_adminDisplay;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _sa = !isNull (findDisplay 3100);
private _target = [] call life_fnc_adminTarget;
//The selected player's UID and name (Super Admin Menu: also offline)
private _uid = if (_sa) then {life_sa_selected} else {if (isNull _target) then {""} else {getPlayerUID _target}};
private _name = if (!isNull _target) then {_target getVariable ["realname",name _target]} else {
    if (_sa && {!(_uid isEqualTo "")}) then {life_sa_record param [0,_uid]} else {""}
};
private _fnc_clean = {params ["_t"]; toString ((toArray _t) - [60,62,38])};

private _fnc_showInfo = {
    private _who = if (_uid isEqualTo "") then {
        format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_SelectPlayer"]
    } else {
        format ["<t color='#FFFFFF'>%1</t>%2",[_name] call _fnc_clean,["",format [" <t color='#9A9A9A'>(%1)</t>",localize "STR_SA_Offline"]] select (isNull _target)]
    };
    (_display displayCtrl 3005) ctrlSetStructuredText parseText format [
        "<t size='0.9'><t color='#B5B5B5'>%1</t> %2<br/><t color='#9A9A9A' size='0.85'>%3</t></t>",
        localize "STR_Admin_JailTarget",_who,localize "STR_Admin_JailHelp"
    ];
};

private _fnc_status = {
    private _ctrl = _display displayCtrl 3012;
    if (_uid isEqualTo "") exitWith {_ctrl ctrlSetStructuredText parseText "";};
    life_admin_jailStatus params [["_sUid",""],["_police",false],["_adminJail",[]]];
    if !(_sUid isEqualTo _uid) exitWith {_ctrl ctrlSetStructuredText parseText format ["<t color='#9A9A9A' size='0.9'>%1</t>",localize "STR_ANOTF_Query"];};

    private _yesNo = {params ["_yes"]; format ["<t color='%1'>%2</t>",["#3BFF5C","#FF3B3B"] select _yes,localize (["STR_Global_No","STR_Global_Yes"] select _yes)]};
    private _text = format ["<t color='#B5B5B5'>%1</t> %2<br/>",localize "STR_Admin_JailPoliceStatus",[_police] call _yesNo];
    if (_adminJail isEqualTo []) then {
        _text = _text + format ["<t color='#B5B5B5'>%1</t> %2",localize "STR_Admin_JailAdminStatus",[false] call _yesNo];
    } else {
        _adminJail params ["_seconds","_reason","_by"];
        _text = _text + format ["<t color='#B5B5B5'>%1</t> %2 <t color='#9A9A9A'>(%3)</t><br/><t color='#B5B5B5'>%4</t> %5<br/><t color='#B5B5B5'>%6</t> %7",
            localize "STR_Admin_JailAdminStatus",[true] call _yesNo,format [localize "STR_Admin_JailLeft",[_seconds,"HH:MM:SS"] call BIS_fnc_secondsToString],
            localize "STR_Admin_JailReason",[_reason] call _fnc_clean,
            localize "STR_Admin_JailBy",[_by] call _fnc_clean];
    };
    _ctrl ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>",_text];
};

private _fnc_confirm = {
    params ["_text","_title"];
    [_text,_title,localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage
};

switch (_mode) do {
    case "toggle": {
        if (life_admin_jailMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["jail"] call life_fnc_adminSetPanel;
        (_display displayCtrl 3006) ctrlSetText "10";
        (_display displayCtrl 3009) ctrlSetText "";
        ["select"] call life_fnc_adminJail;
    };

    case "select": {
        if !(life_admin_jailMode) exitWith {};
        call _fnc_showInfo;
        call _fnc_status; //"Querying..." until the status arrives
        if !(_uid isEqualTo "") then {[player,_uid,"status"] remoteExec ["TON_fnc_adminJailStatus",RSERV];};
    };

    case "showStatus": {
        call _fnc_status;
    };

    case "jail": {
        if (isNull _target) exitWith {hint localize ([ "STR_ANOTF_SelectPlayer","STR_Admin_JailOnlineOnly"] select (!(_uid isEqualTo "")));};
        if (!alive _target) exitWith {hint localize "STR_ANOTF_PlayerDead";};

        private _text = ctrlText (_display displayCtrl 3006);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _minutes = round (parseNumber _text);
        if (_minutes < 1 || {_minutes > MAX_MINUTES}) exitWith {hint format [localize "STR_Admin_JailBadTime",MAX_MINUTES];};

        private _reason = ctrlText (_display displayCtrl 3009);
        while {(_reason select [0,1]) isEqualTo " "} do {_reason = _reason select [1];};
        if (_reason isEqualTo "") exitWith {hint localize "STR_Admin_JailNoReason";};

        if !([format [localize "STR_Admin_JailConfirm",_name,_minutes,_reason],localize "STR_Admin_Jail"] call _fnc_confirm) exitWith {hint localize "STR_NOTF_ActionCancel";};

        [player,_target,_minutes,_reason] remoteExec ["TON_fnc_adminJail",RSERV];
        hint format [localize "STR_ANOTF_Jailed",_name,_minutes];
        if !(isNull _display) then {(_display displayCtrl 3009) ctrlSetText "";};
        //Status again once it's saved
        [_uid] spawn {
            uiSleep 2;
            if (life_admin_jailMode) then {[player,_this select 0,"status"] remoteExec ["TON_fnc_adminJailStatus",RSERV];};
        };
    };

    case "release";
    case "unjail": {
        if (_uid isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        life_admin_jailStatus params [["_sUid",""],["_police",false],["_adminJail",[]]];
        private _release = _mode isEqualTo "release";
        //Status says they're not in that jail: nothing to do
        private _notIn = _sUid isEqualTo _uid && {[_adminJail isEqualTo [],!_police] select _release};
        if (_notIn) exitWith {hint localize (["STR_Admin_JailNotAdminJailed","STR_Admin_JailNotPoliceJailed"] select _release);};
        if !([format [localize (["STR_Admin_UnjailConfirm","STR_Admin_ReleaseConfirm"] select _release),_name],localize (["STR_Admin_Unjail","STR_Admin_Release"] select _release)] call _fnc_confirm) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,_uid,_mode] remoteExec ["TON_fnc_adminJailStatus",RSERV]; //Replies with the new status
    };
};
