#include "..\..\script_macros.hpp"
/*
    File: fn_craftMenu.sqf

    Description:
    The workbench (crafting) menu, dialog\workbench.hpp. Recipes: config\Config_Crafting.hpp.
    It only shows the workbench and sends requests: everything that changes it
    (moving items, crafting, cancelling) is done by the server (life_server
    Functions\Housing\fn_craft.sqf / fn_craftLoop.sqf), which publishes the
    workbench's Trunk, life_craft_slots, life_craft_queue and life_craft_current.
    While open, the menu redraws whenever those change, and updates the progress
    bar 5 times a second. Closes if you walk away or the workbench is gone.

    PARAMETERS:
        0: STRING - "open" (1: the workbench)
                    "draw"      Redraw the lists, queue and description
                    "recipe"    A recipe was picked in the Recipe Book
                    "pickSlot"  (1: 0 = Tools, 1 = Ingredients) an item was picked there
                    "moveIn"    Inventory -> Tools / Ingredients (the amount in the box)
                    "moveOut"   Tools / Ingredients -> Inventory
                    "max"       Put the most you can make in the craft amount box
                    "craft"     Craft the selected recipe
                    "cancel"    Cancel the selected queue entry
*/
#define IDD 3800
#define GREY [0.6,0.6,0.6,1]
#define GOOD "#7CDB6A"
#define BAD "#FF5A4F"
#define LABEL "#B5B5B5"

disableSerialization;
params [["_mode","",[""]],["_arg",objNull]];

private _display = findDisplay IDD;
private _bench = missionNamespace getVariable ["life_craft_bench",objNull];
private _recipes = missionConfigFile >> "Crafting" >> "Recipes";

//--- Helpers
private _fnc_itemName = {
    params ["_item"];
    private _n = getText (missionConfigFile >> "VirtualItems" >> _item >> "displayName");
    if (isLocalized _n) then {_n = localize _n;};
    [_n,_item] select (_n isEqualTo "")
};
private _fnc_itemIcon = {
    params ["_item"];
    getText (missionConfigFile >> "VirtualItems" >> _item >> "icon")
};
private _fnc_recipeName = {
    params ["_recipe"];
    private _n = getText (_recipes >> _recipe >> "displayName");
    if (isLocalized _n) then {_n = localize _n;};
    [_n,_recipe] select (_n isEqualTo "")
};
//Seconds -> "m:ss" (or "12s")
private _fnc_time = {
    params ["_s"];
    _s = ceil (_s max 0);
    if (_s < 60) exitWith {format ["%1s",_s]};
    format ["%1:%2%3",floor (_s / 60),["","0"] select ((_s mod 60) < 10),_s mod 60]
};
//Plain text for structured text (no tags)
private _fnc_plain = {
    params ["_s"];
    (_s splitString "<>") joinString ""
};
private _fnc_slots = {
    private _s = _bench getVariable ["life_craft_slots",[[],[]]];
    [_s param [0,[]],_s param [1,[]]]
};
private _fnc_amount = {
    params ["_idc"];
    private _text = ctrlText (_display displayCtrl _idc);
    if !([_text] call TON_fnc_isnumber) exitWith {-1};
    floor (parseNumber _text)
};
//Requests: not more than 4 a second
private _fnc_canSend = {
    if (diag_tickTime < (missionNamespace getVariable ["life_craft_nextSend",0])) exitWith {false};
    life_craft_nextSend = diag_tickTime + 0.25;
    true
};

switch (_mode) do {
    case "open": {
        if (!(_arg isEqualType objNull) || {isNull _arg} || {(_arg getVariable ["life_placeable",[]]) isEqualTo []}) exitWith {};
        if (dialog) then {closeDialog 0;};
        life_craft_bench = _arg;
        life_craft_slot = -1;
        life_craft_snapshot = [];
        life_craft_drawing = false;
        if !(createDialog "life_workbench_menu") exitWith {};
        _display = findDisplay IDD;
        _bench = _arg;

        //Recipe Book: category headers, then recipes, both alphabetical
        private _list = _display displayCtrl 3804;
        private _all = ("true" configClasses _recipes) apply {
            private _cat = getText (_x >> "category");
            if (isLocalized _cat) then {_cat = localize _cat;};
            if (_cat isEqualTo "") then {_cat = localize "STR_Craft_Other";};
            [toLower _cat,_cat,toLower ([configName _x] call _fnc_recipeName),configName _x]
        };
        _all sort true;
        private _lastCat = "";
        {
            _x params ["","_cat","","_class"];
            if !(_cat isEqualTo _lastCat) then {
                _lastCat = _cat;
                private _h = _list lbAdd format ["- %1 -",_cat];
                _list lbSetColor [_h,[0.3843,0.7019,0.8862,1]];
                _list lbSetData [_h,""];
            };
            private _i = _list lbAdd ("  " + ([_class] call _fnc_recipeName));
            _list lbSetData [_i,_class];
            (getArray (_recipes >> _class >> "result")) params [["_rItem",""]];
            private _icon = [_rItem] call _fnc_itemIcon;
            if !(_icon isEqualTo "") then {_list lbSetPicture [_i,_icon];};
        } forEach _all;
        if (_all isEqualTo []) then {_list lbAdd localize "STR_Craft_NoRecipes";};

        ["draw"] call life_fnc_craftMenu;

        //Keep it up to date while it's open
        [] spawn {
            disableSerialization;
            private _bench = life_craft_bench;
            while {!isNull (findDisplay IDD)} do {
                if (isNull _bench || {!alive player} || {(player distance _bench) > 6} || {(_bench getVariable ["life_placeable",[]]) isEqualTo []}) exitWith {closeDialog 0;};
                private _snap = [_bench getVariable ["Trunk",[[],0]],_bench getVariable ["life_craft_slots",[[],[]]],_bench getVariable ["life_craft_queue",[]]];
                if !(_snap isEqualTo life_craft_snapshot) then {["draw"] call life_fnc_craftMenu;};

                //Progress bar: the item being made now
                private _display = findDisplay IDD;
                private _cur = _bench getVariable ["life_craft_current",[]];
                private _queue = _bench getVariable ["life_craft_queue",[]];
                private _first = _queue param [0,[]];
                if (!(_cur isEqualTo []) && {!(_first isEqualTo [])} && {(_cur select 0) isEqualTo (_first select 0)}) then {
                    _cur params ["","_recipe","_start","_end"];
                    _first params ["","","_total","_made"];
                    private _name = getText (missionConfigFile >> "Crafting" >> "Recipes" >> _recipe >> "displayName");
                    if (isLocalized _name) then {_name = localize _name;};
                    private _left = ceil ((_end - serverTime) max 0);
                    private _leftText = if (_left < 60) then {format ["%1s",_left]} else {format ["%1:%2%3",floor (_left / 60),["","0"] select ((_left mod 60) < 10),_left mod 60]};
                    (_display displayCtrl 3820) ctrlSetText format [localize "STR_Craft_Crafting",_name,(_made + 1) min _total,_total,_leftText];
                    (_display displayCtrl 3821) progressSetPosition (((serverTime - _start) / ((_end - _start) max 0.01)) min 1 max 0);
                } else {
                    (_display displayCtrl 3820) ctrlSetText localize "STR_Craft_Idle";
                    (_display displayCtrl 3821) progressSetPosition 0;
                };
                uiSleep 0.2;
            };
        };
    };

    case "draw": {
        if (isNull _display || {isNull _bench}) exitWith {};
        life_craft_drawing = true;
        life_craft_snapshot = [_bench getVariable ["Trunk",[[],0]],_bench getVariable ["life_craft_slots",[[],[]]],_bench getVariable ["life_craft_queue",[]]];
        private _slots = call _fnc_slots;

        //[[item, amount], ...] into a list, alphabetical, keeping the selected item selected
        private _fnc_fill = {
            params ["_idc","_items","_keepSel"];
            private _ctrl = _display displayCtrl _idc;
            private _sel = if (lbCurSel _ctrl < 0) then {""} else {_ctrl lbData (lbCurSel _ctrl)};
            lbClear _ctrl;
            private _rows = (_items select {_x isEqualType [] && {count _x >= 2} && {((_x select 1) isEqualType 0) && {(_x select 1) > 0}}}) apply {
                private _n = [_x select 0] call _fnc_itemName;
                [toLower _n,_n,_x select 1,_x select 0]
            };
            _rows sort true;
            {
                _x params ["","_n","_qty","_item"];
                private _i = _ctrl lbAdd format ["%1x %2",_qty,_n];
                _ctrl lbSetData [_i,_item];
                private _icon = [_item] call _fnc_itemIcon;
                if !(_icon isEqualTo "") then {_ctrl lbSetPicture [_i,_icon];};
            } forEach _rows;
            if (_rows isEqualTo []) then {
                private _i = _ctrl lbAdd localize "STR_Craft_Empty";
                _ctrl lbSetColor [_i,GREY];
            };
            if (_keepSel && {!(_sel isEqualTo "")}) then {
                private _i = _rows findIf {(_x select 3) isEqualTo _sel};
                if (_i > -1) then {_ctrl lbSetCurSel _i;};
            };
        };
        [3801,(_bench getVariable ["Trunk",[[],0]]) param [0,[]],true] call _fnc_fill;
        [3802,_slots select 0,life_craft_slot isEqualTo 0] call _fnc_fill;
        [3803,_slots select 1,life_craft_slot isEqualTo 1] call _fnc_fill;

        //Storage used
        private _w = [_bench] call life_fnc_vehicleWeight;
        (_display displayCtrl 3830) ctrlSetText format [localize "STR_Craft_Weight",_w select 1,_w select 0];

        //Queue
        private _q = _display displayCtrl 3822;
        private _qSel = if (lbCurSel _q < 0) then {-1} else {_q lbValue (lbCurSel _q)};
        lbClear _q;
        private _queue = _bench getVariable ["life_craft_queue",[]];
        {
            _x params ["_id","_recipe","_total","_made","_by"];
            private _i = _q lbAdd format [localize "STR_Craft_QueueEntry",_made,_total,[_recipe] call _fnc_recipeName,_by];
            _q lbSetValue [_i,_id];
            (getArray (_recipes >> _recipe >> "result")) params [["_rItem",""]];
            private _icon = [_rItem] call _fnc_itemIcon;
            if !(_icon isEqualTo "") then {_q lbSetPicture [_i,_icon];};
            if (_forEachIndex isEqualTo 0) then {_q lbSetColor [_i,[0.3843,0.7019,0.8862,1]];};
            if (_id isEqualTo _qSel) then {_q lbSetCurSel _i;};
        } forEach _queue;
        if (_queue isEqualTo []) then {
            private _i = _q lbAdd localize "STR_Craft_QueueEmpty";
            _q lbSetColor [_i,GREY];
            _q lbSetValue [_i,-1];
        };

        life_craft_drawing = false;
        ["recipe"] call life_fnc_craftMenu;
    };

    case "recipe": {
        if (isNull _display || {isNull _bench}) exitWith {};
        private _list = _display displayCtrl 3804;
        private _recipe = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        private _text = _display displayCtrl 3805;
        private _rCfg = _recipes >> _recipe;

        private _out = if (_recipe isEqualTo "" || {!isClass _rCfg}) then {
            format ["<t color='%1' size='0.9'>%2</t>",LABEL,localize "STR_Craft_SelectRecipe"]
        } else {
            private _slots = call _fnc_slots;
            private _fnc_have = {
                params ["_list","_item"];
                private _i = _list findIf {(_x param [0,""]) isEqualTo _item};
                if (_i < 0) then {0} else {(_list select _i) param [1,0]}
            };
            //One line per item: icon, amount and name, green if there's enough of it (have / need)
            private _fnc_lines = {
                params ["_need","_list"];
                if (_need isEqualTo []) exitWith {format ["<t color='%1'>  %2</t><br/>",LABEL,localize "STR_Craft_None"]};
                (_need apply {
                    _x params [["_item",""],["_qty",1]];
                    private _have = [_list,_item] call _fnc_have;
                    format ["  <img image='%1'/> <t color='%2'>%3x %4</t> <t color='%5'>(%6)</t><br/>",
                        [_item] call _fnc_itemIcon,[BAD,GOOD] select (_have >= _qty),_qty,[[_item] call _fnc_itemName] call _fnc_plain,LABEL,_have]
                }) joinString ""
            };
            private _desc = getText (_rCfg >> "description");
            if (isLocalized _desc) then {_desc = localize _desc;};
            private _cat = getText (_rCfg >> "category");
            if (isLocalized _cat) then {_cat = localize _cat;};
            (getArray (_rCfg >> "result")) params [["_rItem",""],["_rQty",1]];
            private _can = ([_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax) min (getNumber (missionConfigFile >> "Crafting" >> "maxAmount"));

            format ["<t size='1.1' font='RobotoCondensedBold'>%1</t> <t color='%2'>(%3)</t><br/><t color='#E0E0E0' size='0.9'>%4</t><br/><br/>",
                [[_recipe] call _fnc_recipeName] call _fnc_plain,LABEL,[_cat] call _fnc_plain,[_desc] call _fnc_plain]
            + format ["<t color='%1'>%2</t><br/>",LABEL,localize "STR_Craft_ToolsNeeded"] + ([getArray (_rCfg >> "tools"),_slots select 0] call _fnc_lines)
            + format ["<t color='%1'>%2</t><br/>",LABEL,localize "STR_Craft_IngredientsNeeded"] + ([getArray (_rCfg >> "ingredients"),_slots select 1] call _fnc_lines)
            + format ["<t color='%1'>%2</t><br/>  <img image='%3'/> %4x %5<br/>",LABEL,localize "STR_Craft_Makes",[_rItem] call _fnc_itemIcon,_rQty,[[_rItem] call _fnc_itemName] call _fnc_plain]
            + format ["<t color='%1'>%2</t> %3<br/>",LABEL,localize "STR_Craft_Time",[getNumber (_rCfg >> "time")] call _fnc_time]
            + format ["<t color='%1'>%2</t> <t color='%3'>%4</t>",LABEL,localize "STR_Craft_CanMake",[BAD,GOOD] select (_can > 0),_can]
        };
        _text ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>",_out];

        //Grow the text to fit, so the panel scrolls
        private _group = _display displayCtrl 3806;
        private _pos = ctrlPosition _text;
        _pos set [3,(ctrlTextHeight _text) max (((ctrlPosition _group) select 3) - 0.01)];
        _text ctrlSetPosition _pos;
        _text ctrlCommit 0;
        (_display displayCtrl 3808) ctrlEnable !(_recipe isEqualTo "");
    };

    case "pickSlot": {
        //Picking in Tools clears Ingredients' selection and the other way round (not while redrawing)
        if (isNull _display || {missionNamespace getVariable ["life_craft_drawing",false]}) exitWith {};
        private _col = [_arg,0] select !(_arg isEqualType 0);
        private _ctrl = _display displayCtrl ([3802,3803] select _col);
        if (lbCurSel _ctrl < 0) exitWith {};
        life_craft_slot = _col;
        life_craft_drawing = true;
        (_display displayCtrl ([3803,3802] select _col)) lbSetCurSel -1;
        life_craft_drawing = false;
    };

    case "moveIn": {
        if (isNull _display || {isNull _bench}) exitWith {};
        private _ctrl = _display displayCtrl 3801;
        private _item = if (lbCurSel _ctrl < 0) then {""} else {_ctrl lbData (lbCurSel _ctrl)};
        if (_item isEqualTo "") exitWith {hint localize "STR_Global_NoSelection";};
        private _qty = [3812] call _fnc_amount;
        if (_qty < 1) exitWith {hint localize "STR_MISC_WrongNumFormat";};
        if !(call _fnc_canSend) exitWith {};
        ["move",player,_bench,[_item,_qty,true]] remoteExecCall ["TON_fnc_craft",RSERV];
    };

    case "moveOut": {
        if (isNull _display || {isNull _bench}) exitWith {};
        if !(life_craft_slot in [0,1]) exitWith {hint localize "STR_Global_NoSelection";};
        private _ctrl = _display displayCtrl ([3802,3803] select life_craft_slot);
        private _item = if (lbCurSel _ctrl < 0) then {""} else {_ctrl lbData (lbCurSel _ctrl)};
        if (_item isEqualTo "") exitWith {hint localize "STR_Global_NoSelection";};
        private _qty = [3812] call _fnc_amount;
        if (_qty < 1) exitWith {hint localize "STR_MISC_WrongNumFormat";};
        if !(call _fnc_canSend) exitWith {};
        ["move",player,_bench,[_item,_qty,false,life_craft_slot]] remoteExecCall ["TON_fnc_craft",RSERV];
    };

    case "max": {
        if (isNull _display || {isNull _bench}) exitWith {};
        private _list = _display displayCtrl 3804;
        private _recipe = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        if (_recipe isEqualTo "") exitWith {hint localize "STR_Craft_SelectRecipe";};
        private _slots = call _fnc_slots;
        private _can = ([_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax) min (getNumber (missionConfigFile >> "Crafting" >> "maxAmount"));
        (_display displayCtrl 3807) ctrlSetText str (_can max 1);
    };

    case "craft": {
        if (isNull _display || {isNull _bench}) exitWith {};
        private _list = _display displayCtrl 3804;
        private _recipe = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        if (_recipe isEqualTo "") exitWith {hint localize "STR_Craft_SelectRecipe";};
        private _qty = [3807] call _fnc_amount;
        if (_qty < 1) exitWith {hint localize "STR_MISC_WrongNumFormat";};
        //The server checks all of this again
        private _maxAmount = getNumber (missionConfigFile >> "Crafting" >> "maxAmount");
        if (_qty > _maxAmount) exitWith {hint format [localize "STR_Craft_MaxAmount",_maxAmount];};
        private _slots = call _fnc_slots;
        private _can = [_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax;
        if (_can < _qty) exitWith {hint format [localize "STR_Craft_NotEnough",_can min _maxAmount];};
        if !(call _fnc_canSend) exitWith {};
        ["start",player,_bench,[_recipe,_qty]] remoteExecCall ["TON_fnc_craft",RSERV];
    };

    case "cancel": {
        if (isNull _display || {isNull _bench}) exitWith {};
        private _q = _display displayCtrl 3822;
        private _id = if (lbCurSel _q < 0) then {-1} else {_q lbValue (lbCurSel _q)};
        if (_id < 0) exitWith {hint localize "STR_Global_NoSelection";};
        if !(call _fnc_canSend) exitWith {};
        ["cancel",player,_bench,[_id]] remoteExecCall ["TON_fnc_craft",RSERV];
    };
};
