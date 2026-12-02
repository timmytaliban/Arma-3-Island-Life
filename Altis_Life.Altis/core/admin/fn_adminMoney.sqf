#include "..\..\script_macros.hpp"
/*
    File: fn_adminMoney.sqf

    Description:
    The admin menu's Modify Cash Money / Modify Bank Money panel (centre
    column). Shows the selected player's current amount; type a new amount
    and press Set to change it to exactly that (not add to it). No message
    to the player. Others go through the server (TON_fnc_adminSetMoney),
    which checks your admin level and makes the player's game set it and
    save (fn_adminMoneyReceive.sqf). Yourself is done straight away.

    The current amount comes from the player info query (fn_adminInfo.sqf
    stores it in life_admin_infoMoney when a player is selected).

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel (1: STRING - "cash" or "bank")
                    "select" Player selection / info changed: refresh the panel
                    "set"    Set the selected player's money to the typed amount
        1: STRING - "cash" or "bank" (for "toggle")
*/
#define MIN_ADMIN_LEVEL 4
#define MAX_MONEY 999999999

disableSerialization;
params [["_mode","",[""]],["_type","cash",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _target = lbData [2902,lbCurSel 2902];
_target = if (_target isEqualTo "") then {objNull} else {call compile format ["%1",_target]};
if (isNil "_target") then {_target = objNull;};

//Who's selected and their current amount
private _fnc_showInfo = {
    private _text = if (isNull _target) then {
        format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_SelectPlayer"]
    } else {
        life_admin_infoMoney params ["_infoUnit","_bank","_cash"];
        private _amount = if (_target isEqualTo player) then {
            format ["$%1",[[CASH,BANK] select (life_admin_moneyMode isEqualTo "bank")] call life_fnc_numberText]
        } else {
            if (_infoUnit isEqualTo _target) then {
                format ["$%1",[[_cash,_bank] select (life_admin_moneyMode isEqualTo "bank")] call life_fnc_numberText]
            } else {
                localize "STR_ANOTF_Query" //Still waiting for their info
            };
        };
        format ["<t color='#B5B5B5'>%1</t> %2<br/><t color='#B5B5B5'>%3</t> <t color='#3BFF5C'>%4</t>",
            localize "STR_Admin_CompTarget",
            toString ((toArray (_target getVariable ["realname",name _target])) - [60,62,38]), //Without < > & (would break the formatting)
            localize (["STR_Admin_MoneyCurrentCash","STR_Admin_MoneyCurrentBank"] select (life_admin_moneyMode isEqualTo "bank")),
            _amount
        ]
    };
    (_display displayCtrl 2989) ctrlSetStructuredText parseText format ["<t size='0.9'>%1<br/><br/>%2</t>",localize "STR_Admin_MoneyHelp",_text];
};

switch (_mode) do {
    case "toggle": {
        if !(_type in ["cash","bank"]) exitWith {};
        if (life_admin_moneyMode isEqualTo _type) exitWith {["info"] call life_fnc_adminSetPanel;};
        life_admin_moneyMode = _type; //Before opening, so the command shows green
        ["money"] call life_fnc_adminSetPanel;
        (_display displayCtrl 2917) ctrlSetText localize (["STR_Admin_MoneyCash","STR_Admin_MoneyBank"] select (_type isEqualTo "bank"));
        (_display displayCtrl 2990) ctrlSetText "";
        call _fnc_showInfo;
    };

    case "select": {
        if (life_admin_moneyMode isEqualTo "") exitWith {};
        call _fnc_showInfo;
    };

    case "set": {
        if (life_admin_moneyMode isEqualTo "") exitWith {};
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};

        private _text = ctrlText (_display displayCtrl 2990);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _amount = round (parseNumber _text);
        if (_amount < 0 || {_amount > MAX_MONEY}) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        if (_target isEqualTo player) then {
            [_amount,life_admin_moneyMode] call life_fnc_adminMoneyReceive;
            [["STR_Admin_MoneyCash","STR_Admin_MoneyBank"] select (life_admin_moneyMode isEqualTo "bank"),player,format ["Set own %1 to $%2",life_admin_moneyMode,[_amount] call life_fnc_numberText]] call life_fnc_adminLog;
        } else {
            [player,_target,_amount,life_admin_moneyMode] remoteExec ["TON_fnc_adminSetMoney",RSERV];
            life_admin_infoMoney = [objNull,0,0]; //Shows "querying" until the new amount comes back
        };

        hint format [
            localize (["STR_ANOTF_MoneySetCash","STR_ANOTF_MoneySetBank"] select (life_admin_moneyMode isEqualTo "bank")),
            _target getVariable ["realname",name _target],
            [_amount] call life_fnc_numberText
        ];
        (_display displayCtrl 2990) ctrlSetText "";
        call _fnc_showInfo;

        //Ask for their info again so the panel (and Player Info) shows the new amount
        [] spawn {
            uiSleep 1;
            if (!isNull (findDisplay 2900)) then {[] spawn life_fnc_adminQuery;};
        };
    };
};
