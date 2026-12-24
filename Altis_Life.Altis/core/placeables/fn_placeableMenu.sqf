#include "..\..\script_macros.hpp"
/*
    File: fn_placeableMenu.sqf

    Description:
    House Placeables: a placed object's interaction menu (interaction key on it,
    fn_actionKeyHandler.sqf). Uses the standard interaction menu (pInteraction_Menu).
    Owner and anyone with the house's keys:
        Use       Its onUse (Config_Placeables.hpp). Not shown if it has no useText.
        Storage   Its virtual item storage (the trunk menu, fn_openInventory.sqf). Only with storage > 0.
        Gear      Its gear inventory. Only with gearStorage = 1.
    Owner only:
        Pick Up   Back to the inventory, once its storage is empty (TON_fnc_placeableRemove;
                  answer in fn_placeableResult.sqf)
    Police:
        Search    Its virtual storage for illegal items, like a storage box (fn_containerInvSearch.sqf).
                  Only with storage > 0.

    PARAMETERS:
        0: STRING - "open" (1: the object), "use" or "pickup"
*/
#define TITLE 37401
params [["_mode","open",[""]],["_obj",objNull,[objNull]]];
disableSerialization;

switch (_mode) do {
    case "open": {
        private _data = _obj getVariable ["life_placeable",[]];
        if (isNull _obj || {_data isEqualTo []}) exitWith {};
        _data params ["","_type","_ownerUid"];
        private _cfg = missionConfigFile >> "Placeables" >> "Objects" >> _type;
        if !(isClass _cfg) exitWith {};
        if (!dialog) then {createDialog "pInteraction_Menu";};
        private _display = findDisplay 37400;
        if (isNull _display) exitWith {};
        life_placeable_target = _obj;

        {(_display displayCtrl _x) ctrlShow false;} forEach [37450,37451,37452,37453,37454,37455,37456,37457];
        private _name = getText (_cfg >> "displayName");
        if (isLocalized _name) then {_name = localize _name;};
        (_display displayCtrl TITLE) ctrlSetText _name;

        private _house = nearestObject [_obj,"House"];
        private _isOwner = _ownerUid isEqualTo getPlayerUID player;
        private _hasKeys = _isOwner || {_house in life_vehicles};
        private _storage = getNumber (_cfg >> "storage") > 0;
        private _gear = (getNumber (_cfg >> "gearStorage")) isEqualTo 1;

        //The buttons it gets, top to bottom: [text, code]
        private _buttons = [];
        if (playerSide isEqualTo west) then {
            //Police: search its storage for illegal items, like a storage box (fn_containerInvSearch.sqf)
            if (_storage) then {_buttons pushBack [localize "STR_vInAct_SearchContainer","[life_placeable_target] spawn life_fnc_containerInvSearch;"];};
        } else {
            if (_hasKeys) then {
                private _useText = getText (_cfg >> "useText");
                if !(_useText isEqualTo "") then {_buttons pushBack [[_useText,localize _useText] select (isLocalized _useText),"[""use""] call life_fnc_placeableMenu;"];};
                if (_storage) then {_buttons pushBack [localize "STR_Place_Storage","[life_placeable_target] spawn life_fnc_openInventory;"];};
                if (_gear) then {_buttons pushBack [localize "STR_Place_Gear","player action [""Gear"",life_placeable_target];"];};
            };
            if (_isOwner) then {_buttons pushBack [localize "STR_Place_PickUp","[""pickup""] call life_fnc_placeableMenu;"];};
        };
        {
            private _btn = _display displayCtrl (37450 + _forEachIndex);
            _btn ctrlSetText (_x select 0);
            _btn buttonSetAction ("closeDialog 0; " + (_x select 1));
            _btn ctrlShow true;
        } forEach (_buttons select [0,8]);
    };

    case "use": {
        private _obj = life_placeable_target;
        private _data = _obj getVariable ["life_placeable",[]];
        if (isNull _obj || {_data isEqualTo []}) exitWith {};
        private _code = getText (missionConfigFile >> "Placeables" >> "Objects" >> (_data select 1) >> "onUse");
        if !(_code isEqualTo "") then {_obj call compile _code;};
    };

    case "pickup": {
        private _obj = life_placeable_target;
        private _data = _obj getVariable ["life_placeable",[]];
        if (isNull _obj || {_data isEqualTo []}) exitWith {};
        _data params ["","_type","_ownerUid"];
        if !(_ownerUid isEqualTo getPlayerUID player) exitWith {hint localize "STR_Place_NotYours";};
        if (life_placeable_pending || {life_action_inUse}) exitWith {hint localize "STR_NOTF_ActionDelay";};
        //Its storage must be empty (the server checks too)
        private _hasItems = count ((_obj getVariable ["Trunk",[[],0]]) param [0,[]]) > 0;
        private _hasGear = (getNumber (missionConfigFile >> "Placeables" >> "Objects" >> _type >> "gearStorage")) isEqualTo 1
            && {([getItemCargo _obj,getMagazineCargo _obj,getWeaponCargo _obj,getBackpackCargo _obj] findIf {count (_x param [0,[]]) > 0}) > -1};
        private _hasCraft = ((_obj getVariable ["life_craft_slots",[[],[]]]) findIf {count _x > 0}) > -1; //Workbench Tools / Ingredients
        if (_hasItems || {_hasGear} || {_hasCraft}) exitWith {hint localize "STR_Place_NotEmpty";};
        private _item = getText (missionConfigFile >> "Placeables" >> "Objects" >> _type >> "item");
        if (([_item,1,life_carryWeight,life_maxWeight] call life_fnc_calWeightDiff) < 1) exitWith {hint localize "STR_Place_NoSpace";};
        life_placeable_pending = true;
        [player,_obj] remoteExec ["TON_fnc_placeableRemove",RSERV];
        [] spawn {uiSleep 15; life_placeable_pending = false;};
    };
};
