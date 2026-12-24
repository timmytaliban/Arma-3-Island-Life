#include "..\..\script_macros.hpp"
/*
    File: fn_placeable.sqf

    Description:
    House Placeables: placing one (Config_Placeables.hpp). Started by using its
    virtual item (fn_useItem.sqf). A preview (only on this computer) stands on the
    floor in front of the player and follows where they look:
        Q / E       Rotate
        Space       Place: the item is used up and the server creates it for everyone
                    and saves it (TON_fnc_placeableAdd; answer in fn_placeableResult.sqf)
        Backspace   Cancel
    Walking and turning still work (fn_keyHandler.sqf passes other keys on).
    Only inside a house the player owns, on its floor. Cancelled if they get in a
    vehicle, die, are restrained / tazed / knocked out or walk out of the house.

    PARAMETERS:
        0: STRING - "start" (1: the virtual item), "frame", "key" (1: key code), "place" or "cancel"

    RETURNS:
        "start": BOOL - true if the item is a placeable (whether or not placing started)
        "key":   BOOL - true if the key was used
*/
#define KEY_Q 16
#define KEY_E 18
#define KEY_SPACE 57
#define KEY_BACKSPACE 14
#define REACH 1.8
params [["_mode","",[""]],["_arg",""]];
private _cfg = missionConfigFile >> "Placeables";

//The house the player is in and owns, or objNull
private _fnc_myHouse = {
    private _house = nearestObject [player,"House"];
    if (isNull _house) exitWith {objNull};
    if !(((_house getVariable ["house_owner",[]]) param [0,""]) isEqualTo getPlayerUID player) exitWith {objNull};
    _house
};

//[] = the house has none of this type yet (one of each per house), or [stringtable key, text]
private _fnc_room = {
    params ["_house","_type"];
    private _placed = (_house getVariable ["placeables",[]]) select {!isNull _x};
    if ((_placed findIf {((_x getVariable ["life_placeable",[]]) param [1,""]) isEqualTo _type}) > -1) exitWith {
        private _name = getText (_cfg >> "Objects" >> _type >> "displayName");
        if (isLocalized _name) then {_name = localize _name;};
        ["STR_Place_TypeFull",_name]
    };
    []
};

private _fnc_end = {
    if (!isNil "life_placeable_frameEH") then {removeMissionEventHandler ["EachFrame",life_placeable_frameEH]; life_placeable_frameEH = nil;};
    if (!isNull life_placeable_obj) then {deleteVehicle life_placeable_obj;};
    life_placeable_obj = objNull;
    life_placeable_active = false;
    life_placeable_spot = [];
};

switch (_mode) do {
    case "start": {
        private _item = _arg;
        private _type = ("true" configClasses (_cfg >> "Objects")) findIf {getText (_x >> "item") isEqualTo _item};
        if (_type isEqualTo -1) exitWith {false};
        _type = configName (("true" configClasses (_cfg >> "Objects")) select _type);
        private _typeCfg = _cfg >> "Objects" >> _type;

        closeDialog 0;
        if (life_placeable_active || {life_container_active}) exitWith {true};
        if (life_action_inUse || {life_placeable_pending}) exitWith {hint localize "STR_NOTF_ActionDelay"; true};
        if !(isNull objectParent player) exitWith {hint localize "STR_Place_InVehicle"; true};
        if (player getVariable ["restrained",false] || {life_istazed} || {life_isknocked}) exitWith {true};
        if (ITEM_VALUE(_item) < 1) exitWith {true};

        private _house = [] call _fnc_myHouse;
        if (isNull _house) exitWith {hint localize "STR_Place_NotOwner"; true};
        if !([player] call life_fnc_playerInBuilding) exitWith {hint localize "STR_Place_NotInside"; true};
        private _room = [_house,_type] call _fnc_room;
        if !(_room isEqualTo []) exitWith {hint format [localize (_room select 0),_room select 1]; true};

        private _class = getText (_typeCfg >> "className");
        if !(isClass (configFile >> "CfgVehicles" >> _class)) exitWith {diag_log format ["[PLACEABLES] %1: className %2 doesn't exist",_type,_class]; true};

        //Preview: only on this computer, no physics
        private _obj = _class createVehicleLocal [0,0,0];
        _obj enableSimulation false;
        _obj allowDamage false;
        _obj hideObject true; //Shown once it has a spot

        life_placeable_active = true;
        life_placeable_obj = _obj;
        life_placeable_type = _type;
        life_placeable_item = _item;
        life_placeable_house = _house;
        life_placeable_yaw = 0;
        life_placeable_spot = [];
        life_placeable_frameEH = addMissionEventHandler ["EachFrame",{["frame"] call life_fnc_placeable;}];
        hint parseText localize "STR_Place_Help";
        true
    };

    case "frame": {
        if (!life_placeable_active) exitWith {call _fnc_end;};
        if (!alive player || {!(isNull objectParent player)} || {player getVariable ["restrained",false]} || {life_istazed} || {life_isknocked}
            || {isNull life_placeable_house} || {(player distance2D life_placeable_house) > (((boundingBoxReal life_placeable_house) select 2) + 2)}) exitWith {
            call _fnc_end;
            hint localize "STR_Place_Cancelled";
        };
        private _obj = life_placeable_obj;

        //Where they look, REACH in front (stopping short of a wall)
        private _eye = eyePos player;
        private _dir = (getCameraViewDirection player) vectorMultiply [1,1,0];
        if ((vectorMagnitude _dir) < 0.01) then {_dir = vectorDir player;};
        _dir = vectorNormalized _dir;
        private _target = _eye vectorAdd (_dir vectorMultiply REACH);
        private _wall = lineIntersectsSurfaces [_eye,_target,player,_obj,true,1,"GEOM","NONE"];
        if !(_wall isEqualTo []) then {_target = ((_wall select 0) select 0) vectorDiff (_dir vectorMultiply 0.5);};

        //The floor under it: must be the house
        private _floor = lineIntersectsSurfaces [_target vectorAdd [0,0,0.2],_target vectorAdd [0,0,-3],player,_obj,true,1,"GEOM","NONE"];
        private _ok = false;
        if !(_floor isEqualTo []) then {
            (_floor select 0) params ["_hitPos","","_hitObj","_hitParent"];
            if (_hitObj isEqualTo life_placeable_house || {_hitParent isEqualTo life_placeable_house}) then {
                _obj setDir ((getDir player) + life_placeable_yaw);
                _obj setVectorUp [0,0,1];
                _obj setPosASL _hitPos;
                //Stand its lowest point on the floor
                private _bottom = (_obj modelToWorldWorld [0,0,((boundingBoxReal _obj) select 0) select 2]) select 2;
                _obj setPosASL (_hitPos vectorAdd [0,0,(_hitPos select 2) - _bottom]);
                _ok = true;
            };
        };
        _obj hideObject !_ok;
        life_placeable_spot = if (_ok) then {[getPosASL _obj,vectorDir _obj,vectorUp _obj]} else {[]};
    };

    case "key": {
        if (!life_placeable_active) exitWith {false};
        private _code = _arg;
        switch (_code) do {
            case KEY_Q: {life_placeable_yaw = life_placeable_yaw - getNumber (_cfg >> "rotateStep"); true};
            case KEY_E: {life_placeable_yaw = life_placeable_yaw + getNumber (_cfg >> "rotateStep"); true};
            case KEY_SPACE: {["place"] call life_fnc_placeable; true};
            case KEY_BACKSPACE: {["cancel"] call life_fnc_placeable; true};
            default {false};
        };
    };

    case "place": {
        if (!life_placeable_active) exitWith {};
        if (life_placeable_spot isEqualTo []) exitWith {hint localize "STR_Place_BadSpot";};
        private _house = [] call _fnc_myHouse;
        if (isNull _house || {!(_house isEqualTo life_placeable_house)}) exitWith {hint localize "STR_Place_NotOwner";};
        if !([player] call life_fnc_playerInBuilding) exitWith {hint localize "STR_Place_NotInside";};
        private _room = [_house,life_placeable_type] call _fnc_room;
        if !(_room isEqualTo []) exitWith {hint format [localize (_room select 0),_room select 1];};
        if !([false,life_placeable_item,1] call life_fnc_handleInv) exitWith {call _fnc_end;};

        life_placeable_spot params ["_posASL","_vDir","_vUp"];
        life_placeable_pending = true;
        [player,life_placeable_type,ASLToATL _posASL,_vDir,_vUp,_house] remoteExec ["TON_fnc_placeableAdd",RSERV];
        [] spawn {uiSleep 15; life_placeable_pending = false;}; //In case the server never answers
        call _fnc_end;
        hintSilent "";
    };

    case "cancel": {
        if (!life_placeable_active) exitWith {};
        call _fnc_end;
        hint localize "STR_Place_Cancelled";
    };
};
