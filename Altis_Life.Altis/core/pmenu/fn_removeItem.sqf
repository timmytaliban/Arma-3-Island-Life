#include "..\..\script_macros.hpp"
/*
    File: fn_removeItem.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Destroys the selected item & amount from the players virtual inventory.

    Closes the player menu and plays the same kneeling animation and progress
    bar as gutting an animal. Items are destroyed one at a time; the time per
    item depends on its weight:
        weight <= 2         5 seconds
        weight <= 5         7 seconds
        weight < 20        10 seconds
        weight >= 20       15 seconds

    Each time an item is destroyed a red "1x <item> destroyed!" message shows
    above the progress bar for 3 seconds. The bar shows progress over the
    whole amount entered.

    The process is interrupted (and the bar / message removed) if the player
    moves (W/A/S/D), dies, is tazed, knocked out, restrained, surrenders or
    gets into a vehicle. Items not yet destroyed stay in the inventory.
*/
disableSerialization;
private _data = lbData[2005,(lbCurSel 2005)];
private _value = ctrlText 2010;

if (_data isEqualTo "") exitWith {hint localize "STR_NOTF_didNotSelectToRemove";};
if (!([_value] call TON_fnc_isnumber)) exitWith {hint localize "STR_NOTF_notNumberFormat";};
if (parseNumber(_value) <= 0) exitWith {hint localize "STR_NOTF_enterAmountRemove";};
if (ITEM_ILLEGAL(_data) isEqualTo 1 && ([west,visiblePosition player,100] call life_fnc_nearUnits)) exitWith {titleText[localize "STR_NOTF_illegalItemCannotDispose","PLAIN"]};
if !(isNull objectParent player) exitWith {titleText[localize "STR_NOTF_cannotRemoveInVeh","PLAIN"]};
if (life_action_inUse) exitWith {hint localize "STR_NOTF_ActionDelay";};

private _amount = parseNumber _value;
if (_amount > ITEM_VALUE(_data)) exitWith {hint localize "STR_NOTF_couldNotRemoveThatMuch";};

//Seconds to destroy ONE of this item, based on its weight
private _weight = [_data] call life_fnc_itemWeight;
private _timePerItem = switch (true) do {
    case (_weight <= 2): {5};
    case (_weight <= 5): {7};
    case (_weight < 20): {10};
    default {15};
};

life_action_inUse = true; //Set here (not in the spawn) so a second click can't start another one
closeDialog 0;

[_data,_amount,_timePerItem] spawn {
    disableSerialization;
    params ["_item","_amount","_timePerItem"];

    private _anim = "AinvPknlMstpSnonWnonDnon_medic_1";
    private _itemName = ITEM_NAME(_item);
    if (isLocalized _itemName) then {_itemName = localize _itemName;};
    private _isIllegal = ITEM_ILLEGAL(_item) isEqualTo 1;
    private _barText = localize "STR_NOTF_DestroyingItem";

    life_interrupted = false;

    //Progress bar (same one used for gutting animals)
    "progressBar" cutRsc ["life_progress","PLAIN"];
    private _ui = uiNamespace getVariable "life_progress";
    private _progress = _ui displayCtrl 38201;
    private _pgText = _ui displayCtrl 38202;
    _progress progressSetPosition 0;
    _pgText ctrlSetText format ["%1 (0%2)",_barText,"%"];

    //Red "1x <item> destroyed!" message, just above the progress bar
    private _msg = _ui ctrlCreate ["Life_RscStructuredText", -1];
    _msg ctrlSetPosition [0.38140 * safezoneW + safezoneX, 0.06 * safezoneH + safezoneY - 0.045, 0.65, 0.04];
    _msg ctrlCommit 0;
    _msg ctrlShow false;

    private _totalTime = _amount * _timePerItem;
    private _start = diag_tickTime;
    private _destroyed = 0;
    private _msgHideAt = -1;
    private _stopReason = ""; //"" = still running / finished, otherwise why it stopped

    for "_i" from 0 to 1 step 0 do {
        if (alive player && {animationState player != _anim}) then {
            [player,_anim,true] remoteExecCall ["life_fnc_animSync",RCLIENT];
            player switchMove _anim;
            player playMoveNow _anim;
        };
        uiSleep 0.1;

        //Interruptions
        _stopReason = switch (true) do {
            case (!alive player): {"dead"};
            case (life_istazed || life_isknocked): {"stunned"};
            case (player getVariable ["restrained",false]): {"restrained"};
            case (player getVariable ["playerSurrender",false]): {"surrender"};
            case !(isNull objectParent player): {"vehicle"};
            case (life_interrupted): {"interrupted"};
            default {""};
        };
        if !(_stopReason isEqualTo "") exitWith {};

        private _elapsed = diag_tickTime - _start;

        //Destroy each item as its time is reached
        while {_destroyed < _amount && {_elapsed >= ((_destroyed + 1) * _timePerItem)}} do {
            if (_isIllegal && {[west,visiblePosition player,100] call life_fnc_nearUnits}) exitWith {_stopReason = "cops";};
            if !([false,_item,1] call life_fnc_handleInv) exitWith {_stopReason = "missing";};
            _destroyed = _destroyed + 1;

            private _line = text format [localize "STR_NOTF_ItemDestroyed",1,_itemName];
            _line setAttributes ["color","#FF3B3B","align","center","font","RobotoCondensedBold"];
            _msg ctrlSetStructuredText composeText [_line];
            _msg ctrlShow true;
            _msgHideAt = diag_tickTime + 3;
        };
        if !(_stopReason isEqualTo "") exitWith {};

        //Progress is over the whole amount, e.g. 1 of 5 destroyed = 20%
        private _pct = (_elapsed / _totalTime) min 1;
        _progress progressSetPosition _pct;
        _pgText ctrlSetText format ["%1 (%2%3)",_barText,round (_pct * 100),"%"];

        if (_msgHideAt > 0 && {diag_tickTime >= _msgHideAt}) then {_msg ctrlShow false; _msgHideAt = -1;};
        if (_destroyed >= _amount) exitWith {};
    };

    life_action_inUse = false;
    life_interrupted = false;

    if (_stopReason isEqualTo "") then {
        //Finished: free the player, but leave the bar up until the last message has shown for its 3 seconds
        player playActionNow "stop";
        while {_msgHideAt > 0 && {diag_tickTime < _msgHideAt} && {(uiNamespace getVariable ["life_progress",displayNull]) isEqualTo _ui}} do {
            uiSleep 0.1;
        };
        //Only clear the bar if another action hasn't replaced it with its own
        if ((uiNamespace getVariable ["life_progress",displayNull]) isEqualTo _ui) then {"progressBar" cutText ["","PLAIN"];};
    } else {
        //Interrupted: remove the bar and message straight away
        "progressBar" cutText ["","PLAIN"];
        switch (_stopReason) do {
            case "interrupted": {player playActionNow "stop"; titleText[localize "STR_NOTF_ActionCancel","PLAIN"];};
            case "vehicle": {titleText[localize "STR_NOTF_cannotRemoveInVeh","PLAIN"];};
            case "cops": {player playActionNow "stop"; titleText[localize "STR_NOTF_illegalItemCannotDispose","PLAIN"];};
            case "missing": {player playActionNow "stop";};
            default {}; //Dead / stunned / restrained / surrendering already play their own animation
        };
    };

    if (_destroyed > 0) then {
        hint format [localize "STR_NOTF_DestroyedItems",_destroyed,_itemName];
    };
};
