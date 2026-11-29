#include "..\..\script_macros.hpp"
/*
    File: fn_adminCompensate.sqf
    Author: ColinM9991

    Description:
    Compensate dialog buttons (compensate.hpp). Takes the amount from the
    amount box (9922) and, for Cash / Bank, the player selected in the
    player list (9923).
        "self" - Adds the amount to your own cash (as before), and saves it.
        "cash" - Adds the amount to the selected player's cash.
        "bank" - Adds the amount to the selected player's bank account.
    Cash / Bank go through the server (TON_fnc_adminCompensate), which
    checks your admin level, tells everyone who was compensated, and makes
    the player's game add the money and save it.

    PARAMETERS:
        0: STRING - "self", "cash" or "bank"
*/
disableSerialization;
params [["_mode","self",[""]]];

if (FETCH_CONST(life_adminlevel) < 2) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _text = ctrlText 9922;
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
        hint format [localize "STR_ANOTF_Success",[_value] call life_fnc_numberText];
        closeDialog 0;
    } else {
        hint localize "STR_NOTF_ActionCancel";
    };
};

//Cash / Bank for the selected player
private _target = lbData [9923,lbCurSel 9923];
_target = call compile format ["%1",_target];
if (isNil "_target" || {isNull _target}) exitWith {hint localize "STR_ANOTF_SelectPlayer";};

private _targetName = _target getVariable ["realname",name _target];
private _action = [
    format [localize (["STR_ANOTF_CompWarnCash","STR_ANOTF_CompWarnBank"] select (_mode isEqualTo "bank")),[_value] call life_fnc_numberText,_targetName],
    localize "STR_Admin_Compensate",
    localize "STR_Global_Yes",
    localize "STR_Global_No"
] call BIS_fnc_guiMessage;

if (_action) then {
    [player,_target,_value,_mode] remoteExec ["TON_fnc_adminCompensate",RSERV];
    closeDialog 0;
} else {
    hint localize "STR_NOTF_ActionCancel";
};
