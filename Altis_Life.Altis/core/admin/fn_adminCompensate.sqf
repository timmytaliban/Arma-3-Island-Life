#include "..\..\script_macros.hpp"
/*
    File: fn_adminCompensate.sqf
    Author: ColinM9991

    Description:
    The admin menu's Comp panel (centre column). Type an amount, then:
        "self" - Adds the amount to your own cash, and saves it.
        "cash" - Adds the amount to the cash of the player selected on the right.
        "bank" - Adds the amount to the bank account of the player selected on the right.
    Cash / Bank go through the server (TON_fnc_adminCompensate), which
    checks your admin level, tells everyone who was compensated, and makes
    the player's game add the money and save it.

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel
                    "select" Player selection changed: show who's selected
                    "self", "cash" or "bank" (must be spawned: asks to confirm)
*/
#define MIN_ADMIN_LEVEL 2

disableSerialization;
params [["_mode","self",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _target = lbData [2902,lbCurSel 2902];
_target = if (_target isEqualTo "") then {objNull} else {call compile format ["%1",_target]};
if (isNil "_target") then {_target = objNull;};

//"Put the amount you want to compensate:" + who Cash / Bank will go to
private _fnc_showInfo = {
    private _who = if (isNull _target) then {
        format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_SelectPlayer"]
    } else {
        format ["<t color='#FFFFFF'>%1</t>",_target getVariable ["realname",name _target]]
    };
    (_display displayCtrl 2940) ctrlSetStructuredText parseText format [
        "<t size='0.9'>%1<br/><t color='#B5B5B5'>%2</t> %3</t>",
        localize "STR_Admin_Amount",localize "STR_Admin_CompTarget",_who
    ];
};

if (_mode isEqualTo "toggle") exitWith {
    if (life_admin_compMode) exitWith {["info"] call life_fnc_adminSetPanel;};
    ["comp"] call life_fnc_adminSetPanel;
    (_display displayCtrl 2939) ctrlSetText "";
    call _fnc_showInfo;
};

if (_mode isEqualTo "select") exitWith {call _fnc_showInfo;};

private _text = ctrlText (_display displayCtrl 2939);
if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
private _value = parseNumber _text;
if (_value <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

if (_mode isEqualTo "self") exitWith {
    private _action = [
        format [localize "STR_ANOTF_CompWarn",[_value] call life_fnc_numberText],
        localize "STR_Admin_Compensate",
        localize "STR_Global_Yes",
        localize "STR_Global_No"
    ] call BIS_fnc_guiMessage;

    if (_action) then {
        CASH = CASH + _value;
        [0] call SOCK_fnc_updatePartial;
        ["STR_Admin_Compensate",player,format ["Gave self $%1 (cash)",[_value] call life_fnc_numberText]] call life_fnc_adminLog;
        hint format [localize "STR_ANOTF_Success",[_value] call life_fnc_numberText];
        (_display displayCtrl 2939) ctrlSetText "";
    } else {
        hint localize "STR_NOTF_ActionCancel";
    };
};

//Cash / Bank for the selected player
if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};

private _targetName = _target getVariable ["realname",name _target];
private _action = [
    format [localize (["STR_ANOTF_CompWarnCash","STR_ANOTF_CompWarnBank"] select (_mode isEqualTo "bank")),[_value] call life_fnc_numberText,_targetName],
    localize "STR_Admin_Compensate",
    localize "STR_Global_Yes",
    localize "STR_Global_No"
] call BIS_fnc_guiMessage;

if (_action) then {
    [player,_target,_value,_mode] remoteExec ["TON_fnc_adminCompensate",RSERV];
    (_display displayCtrl 2939) ctrlSetText "";
} else {
    hint localize "STR_NOTF_ActionCancel";
};
