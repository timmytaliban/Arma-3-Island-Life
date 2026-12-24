#include "..\..\script_macros.hpp"
/*
    File: fn_plantResult.sqf

    Description:
    Planting System: the server's answer (life_server fn_plantPlace.sqf /
    fn_plantHarvest.sqf / fn_plantBurn.sqf). Only accepted from the server.
        "place"    Not planted: the seed is given back.
        "harvest"  Harvested: the items go in the inventory, and the "used up"
                   harvestRequired items are taken.
        "burn"     Burned: a police reward goes in the bank.

    PARAMETERS:
        0: STRING - "place", "harvest" or "burn"
        1: BOOL   - Done
        2: STRING - Message (stringtable key)
        3: STRING - Goes in the message (%1)
        4: ANY    - "place" (not done): the seed. "harvest": [[item, amount], ...]
                    and the plant type. "burn": the reward
*/
params [["_mode","",[""]],["_ok",false,[false]],["_key","",[""]],["_arg","",[""]],["_data",[]]];
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
#define GREEN [0.3,1,0.35,1]

switch (_mode) do {
    case "place": {
        life_plant_pending = false;
        if (!_ok && {_data isEqualType ""} && {!(_data isEqualTo "")}) then {[true,_data,1] call life_fnc_handleInv;};
    };

    case "harvest": {
        life_plant_pending = false;
        if (_ok && {_data isEqualType []}) then {
            _data params [["_items",[],[[]]],["_type","",[""]]];
            private _got = [];
            {
                _x params [["_item","",[""]],["_amount",0,[0]]];
                if (_amount > 0) then {
                    private _before = ITEM_VALUE(_item);
                    [true,_item,_amount] call life_fnc_handleInv;
                    private _added = (ITEM_VALUE(_item)) - _before;
                    if (_added > 0) then {_got pushBack format ["%1x %2",_added,localize ITEM_NAME(_item)];};
                };
            } forEach _items;
            //Used-up tools / items needed to harvest
            {
                _x params [["_item","",[""]],["_amount",1,[0]],["_consume",0,[0]]];
                if (_consume isEqualTo 1) then {[false,_item,_amount] call life_fnc_handleInv;};
            } forEach getArray (missionConfigFile >> "Planting" >> "Plants" >> _type >> "harvestRequired");
            _arg = _got joinString ", ";
        };
    };

    case "burn": {
        life_plant_pending = false;
        if (_ok && {_data isEqualType 0} && {_data > 0}) then {
            BANK = BANK + _data;
            [1] call SOCK_fnc_updatePartial;
            _arg = [_data] call life_fnc_numberText;
        };
    };
};

[] call life_fnc_hudUpdate;
if (_key isEqualTo "") exitWith {};
private _msg = format [localize _key,_arg];
if (_ok) then {[_msg,GREEN,5] call life_fnc_hudMessage; systemChat _msg;} else {hint _msg; [_msg,[1,0.25,0.25,1],5] call life_fnc_hudMessage;};
