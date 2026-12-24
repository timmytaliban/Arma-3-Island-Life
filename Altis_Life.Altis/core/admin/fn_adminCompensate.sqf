#include "..\..\script_macros.hpp"
/*
    File: fn_adminCompensate.sqf
    Author: ColinM9991

    Description:
    The admin menu's Comp panel (centre column). Type an amount and a justification, then:
        "bank" - Adds the amount to the bank account of the player selected on the right (every admin).
        "cash" - Adds the amount to the cash of the player selected on the right (admin level 3+).
        "self" - Adds the amount to your own cash, and saves it (admin level 3+).
    The justification goes in the ADMIN chat message and the admin logs. It's required
    below admin level 4 (optional from 4).
    Cash / Bank / self all go through the server (TON_fnc_adminCompensate), which checks
    the admin level and justification again, tells everyone (ADMIN chat) who was
    compensated, logs it, and makes the player's game add the money and save it.

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel
                    "select" Player selection changed: show who's selected
                    "self", "cash" or "bank" (must be spawned: asks to confirm)
*/
//Keep in step with the server (life_server fn_adminCompensate.sqf)
#define MIN_ADMIN_LEVEL 1      //Bank
#define LEVEL_CASH_SELF 3      //Cash and To me
#define LEVEL_NO_REASON 4      //Justification optional

disableSerialization;
params [["_mode","self",[""]]];

private _display = ([] call life_fnc_adminDisplay);
if (isNull _display) exitWith {};
private _level = FETCH_CONST(life_adminlevel);
if (_level < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _target = [] call life_fnc_adminTarget; //Selected player (admin menu list, or the Super Admin Menu's if that's open)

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
    (_display displayCtrl 3041) ctrlSetText "";
    //Cash and To me: admin level 3+ (Bank is first, so nothing leaves a gap)
    {(_display displayCtrl _x) ctrlShow (_level >= LEVEL_CASH_SELF);} forEach [2941,2942];
    //Label: "(optional)" from admin level 4
    (_display displayCtrl 3040) ctrlSetText localize (["STR_Admin_CompReason","STR_Admin_CompReasonOptional"] select (_level >= LEVEL_NO_REASON));
    call _fnc_showInfo;
};

if (_mode isEqualTo "select") exitWith {call _fnc_showInfo;};

if (_mode in ["cash","self"] && {_level < LEVEL_CASH_SELF}) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _text = ctrlText (_display displayCtrl 2939);
if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
private _value = parseNumber _text;
if (_value <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

private _reason = ctrlText (_display displayCtrl 3041);
while {(_reason select [0,1]) isEqualTo " "} do {_reason = _reason select [1];};
if (_reason isEqualTo "" && {_level < LEVEL_NO_REASON}) exitWith {hint localize "STR_Admin_CompNoReason";};

//Who it goes to: yourself ("self") or the selected player
if (_mode isEqualTo "self") then {_target = player;};
if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};

private _targetName = _target getVariable ["realname",name _target];
private _question = if (_mode isEqualTo "self") then {
    format [localize "STR_ANOTF_CompWarn",[_value] call life_fnc_numberText]
} else {
    format [localize (["STR_ANOTF_CompWarnCash","STR_ANOTF_CompWarnBank"] select (_mode isEqualTo "bank")),[_value] call life_fnc_numberText,_targetName]
};
private _action = [_question,localize "STR_Admin_Compensate",localize "STR_Global_Yes",localize "STR_Global_No"] call BIS_fnc_guiMessage;

if (_action) then {
    //"self" is cash for yourself
    [player,_target,_value,["cash",_mode] select (_mode isEqualTo "bank"),_reason] remoteExec ["TON_fnc_adminCompensate",RSERV];
    (_display displayCtrl 2939) ctrlSetText "";
    (_display displayCtrl 3041) ctrlSetText "";
} else {
    hint localize "STR_NOTF_ActionCancel";
};
