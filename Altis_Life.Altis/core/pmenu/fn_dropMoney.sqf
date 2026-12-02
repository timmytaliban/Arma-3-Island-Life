#include "..\..\script_macros.hpp"
/*
    File: fn_dropMoney.sqf

    Description:
    Drops the amount of cash typed in the player menu (money box, 2018) on the
    ground in front of the player, as a pile of money. It's the same money
    object that's left on death (fn_dropItems.sqf), so anyone can pick it up
    the usual way (fn_pickupMoney.sqf). Saved straight away.
*/
#define DROP_COOLDOWN 1

if (isNil "life_dropMoney_last") then {life_dropMoney_last = -DROP_COOLDOWN;};
if ((time - life_dropMoney_last) < DROP_COOLDOWN) exitWith {hint localize "STR_NOTF_ActionDelay";};

private _text = ctrlText 2018;
if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
private _amount = floor (parseNumber _text);
if (_amount <= 0) exitWith {hint localize "STR_NOTF_enterAmountDrop";};
if (_amount > CASH) exitWith {hint localize "STR_NOTF_notEnoughMoneyDrop";};
if !(isNull objectParent player) exitWith {titleText [localize "STR_NOTF_cannotDropInVeh","PLAIN"];};
if (!life_use_atm) exitWith {hint localize "STR_NOTF_recentlyRobbedBank";}; //Same rule as giving money

life_dropMoney_last = time;
ctrlEnable [2028,false];

//Take it first, then drop it
CASH = CASH - _amount;
[0] call SOCK_fnc_updatePartial;

private _pos = player modelToWorld [0,1.5,0];
_pos = [_pos select 0,_pos select 1,0];
private _obj = "Land_Money_F" createVehicle _pos;
_obj setVariable ["item",["money",_amount],true];
_obj setPos _pos;
[_obj] remoteExecCall ["life_fnc_simDisable",RANY];

player playMove "AinvPknlMstpSlayWrflDnon";
hint format [localize "STR_NOTF_droppedMoney",[_amount] call life_fnc_numberText];

//Money log, like picking money up (Config_Master.hpp player_moneyLog)
if (LIFE_SETTINGS(getNumber,"player_moneyLog") isEqualTo 1) then {
    money_log = format ["%1 (%2) dropped $%3 on the ground. Bank: $%4 Cash: $%5",profileName,getPlayerUID player,[_amount] call life_fnc_numberText,[BANK] call life_fnc_numberText,[CASH] call life_fnc_numberText];
    publicVariableServer "money_log";
};

[] call life_fnc_p_updateMenu;

[] spawn {
    uiSleep DROP_COOLDOWN;
    ctrlEnable [2028,true];
};
