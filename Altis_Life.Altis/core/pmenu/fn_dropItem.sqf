#include "..\..\script_macros.hpp"
/*
    File: fn_dropItem.sqf
    Author: Based on fn_dropItems.sqf / fn_giveItem.sqf by Bryan "Tonic" Boardwine

    Description:
    Drops the selected item & amount from the player menu onto the
    ground in front of the player, removing it from their virtual
    inventory. The dropped object can be picked up like any item
    dropped on death (see fn_pickupItem.sqf).
*/
disableSerialization;

// Anti-dupe: only one drop request may be processed at a time, with a short cooldown between drops
#define DROP_COOLDOWN 1

if (isNil "life_drop_inUse") then {life_drop_inUse = false;};
if (isNil "life_drop_lastTime") then {life_drop_lastTime = -DROP_COOLDOWN;};

if (life_drop_inUse) exitWith {};
if ((time - life_drop_lastTime) < DROP_COOLDOWN) exitWith {hint localize "STR_NOTF_ActionDelay";};

life_drop_inUse = true;
life_drop_lastTime = time;

private _dropButton = (findDisplay 2001) displayCtrl 2025;
_dropButton ctrlEnable false;

call {
    private _item = lbData [2005, lbCurSel 2005];
    private _value = ctrlText 2010;

    if ((lbCurSel 2005) isEqualTo -1 || {_item isEqualTo ""}) exitWith {
        hint localize "STR_NOTF_didNotSelectToDrop";
    };
    if !([_value] call TON_fnc_isnumber) exitWith {
        hint localize "STR_NOTF_notNumberFormat";
    };

    private _amount = parseNumber _value;
    if (_amount <= 0) exitWith {
        hint localize "STR_NOTF_enterAmountDrop";
    };
    if !(isNull objectParent player) exitWith {
        titleText [localize "STR_NOTF_cannotDropInVeh","PLAIN"];
    };
    if !([false,_item,_amount] call life_fnc_handleInv) exitWith {
        hint localize "STR_NOTF_couldNotDropThatMuch";
    };

    // Object classname comes from the item's dropModel entry in Config_vItems.hpp
    private _model = ITEM_DROPMODEL(_item);

    private _pos = player modelToWorld [0,1.5,0];
    _pos = [(_pos select 0),(_pos select 1),0];

    private _obj = _model createVehicle _pos;
    [_obj] remoteExecCall ["life_fnc_simDisable",RANY];
    _obj setPos _pos;
    _obj setVariable ["item",[_item,_amount],true];

    player playMove "AinvPknlMstpSlayWrflDnon";

    private _itemName = ITEM_NAME(_item);
    if (isLocalized _itemName) then {_itemName = localize _itemName;};
    hint format [localize "STR_NOTF_droppedItem",_amount,_itemName];

    [] call life_fnc_p_updateMenu;
};

life_drop_inUse = false;

// Re-enable the button once the cooldown has passed (if the menu is still open)
[_dropButton] spawn {
    disableSerialization;
    params ["_ctrl"];
    sleep DROP_COOLDOWN;
    if (!isNull _ctrl) then {_ctrl ctrlEnable true;};
};
