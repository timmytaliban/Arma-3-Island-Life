#include "..\..\script_macros.hpp"
/*
    File: fn_dropItems.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Called on death, player drops any 'virtual' items they may be carrying.
    The object spawned for each item is its dropModel in Config_vItems.hpp.
*/
private ["_obj","_unit","_item","_value","_itemName","_pos"];
_unit = _this select 0;

//Random spot in a circle around a point 3m in front of the body, so dropped items don't stack on top of each other
private _fnc_dropPos = {
    private _dir = random 360;
    private _dist = 0.4 + random 1.8;
    private _p = _unit modelToWorld [(sin _dir) * _dist, 3 + ((cos _dir) * _dist), 0];
    [(_p select 0),(_p select 1),0]
};

{
    if (_x isEqualType "") then {_item = _x;} else {_item = configName _x};

    if (_item isEqualTo "life_cash") then {
        //Cash isn't a virtual item, so it keeps its own money model
        if (CASH > 0) then {
            _pos = call _fnc_dropPos;
            _obj = "Land_Money_F" createVehicle _pos;
            _obj setVariable ["item",["money",missionNamespace getVariable [_item,0]],true];
            _obj setPos _pos;
            [_obj] remoteExecCall ["life_fnc_simDisable",RANY];
            missionNamespace setVariable ["CASH",0];
        };
    } else {
        _value = ITEM_VALUE(_item);
        _itemName = ITEM_VARNAME(_item);

        if (_value > 0) then {
            _pos = call _fnc_dropPos;
            _obj = ITEM_DROPMODEL(_item) createVehicle _pos;
            [_obj] remoteExecCall ["life_fnc_simDisable",RANY];
            _obj setPos _pos;
            _obj setVariable ["item",[_item,_value],true];
            missionNamespace setVariable [_itemName,0];
        };
    };
} forEach (("true" configClasses (missionConfigFile >> "VirtualItems")) + ["life_cash"]);
