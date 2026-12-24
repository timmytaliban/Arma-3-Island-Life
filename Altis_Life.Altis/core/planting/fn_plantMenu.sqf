#include "..\..\script_macros.hpp"
/*
    File: fn_plantMenu.sqf

    Description:
    Planting System: the plant's interaction menu (dialog\plant_menu.hpp),
    opened with the interaction key next to a plant (fn_actionKeyHandler.sqf).
        Plant Type, Growth Time (time since planting, counts up until it rots, mm:ss), Harvest Time
        (seconds from planting until it's grown: growTime, fixed), Rot Time (seconds from
        planting until it rots: rotTime, fixed), Ready to Harvest (Yes / No).
        Refreshed twice a second while open.
    Buttons:
        Civilians   Harvest (only once grown), Burn, Exit
        Police      Burn (illegal plants only), Exit
        Others      Exit
    Harvest / Burn: closes the menu, plays the bar (fn_plantProgress.sqf), then the
    server does it (TON_fnc_plantHarvest / TON_fnc_plantBurn; answer in fn_plantResult.sqf).

    PARAMETERS:
        0: STRING - "open", "update", "harvest", "burn" or "canHarvest"
        1: OBJECT - The plant ("open")
        2: CONFIG - The plant's config ("canHarvest": returns [] or [stringtable key, text])
*/
#define IDD 3700
#define IDC_INFO 3701
#define IDC_HARVEST 3702
#define IDC_BURN 3703
params [["_mode","open",[""]],["_plant",objNull,[objNull]]];
disableSerialization;
private _cfgAll = missionConfigFile >> "Planting";

//mm:ss
private _fnc_time = {
    params ["_s"];
    _s = (ceil _s) max 0;
    private _m = floor (_s / 60);
    private _sec = _s - (_m * 60);
    format ["%1%2:%3%4",["","0"] select (_m < 10),_m,["","0"] select (_sec < 10),_sec]
};

//[plant config, seconds since planted (up to rotTime), ready] (or [] if it isn't a plant)
private _fnc_state = {
    params ["_plant"];
    if (isNull _plant) exitWith {[]};
    private _data = _plant getVariable ["life_plant",[]];
    if (_data isEqualTo []) exitWith {[]};
    _data params ["_type","","","_planted"];
    private _cfg = _cfgAll >> "Plants" >> _type;
    if !(isClass _cfg) exitWith {[]};
    private _age = ((serverTime - _planted) max 0) min (getNumber (_cfg >> "rotTime"));
    [_cfg,_age,_age >= getNumber (_cfg >> "growTime")]
};

//Can they harvest: grown, everything harvestRequired, and room for the most it can give (and a seed)
private _fnc_canHarvest = {
    params ["_cfg"];
    private _missing = (getArray (_cfg >> "harvestRequired")) select {
        _x params [["_item","",[""]],["_amount",1,[0]]];
        ITEM_VALUE(_item) < _amount
    };
    if !(_missing isEqualTo []) exitWith {
        ["STR_Plant_Need",(_missing apply {format ["%1x %2",_x param [1,1],localize ITEM_NAME(_x select 0)]}) joinString ", "]
    };
    private _weight = [getText (_cfg >> "seed")] call life_fnc_itemWeight;
    {
        private _item = _x param [0,""];
        private _max = _x param [2,0];
        _weight = _weight + (([_item] call life_fnc_itemWeight) * _max);
    } forEach getArray (_cfg >> "harvestItems");
    if ((life_carryWeight + _weight) > life_maxWeight) exitWith {["STR_Plant_NoSpace",""]};
    []
};

switch (_mode) do {
    case "open": {
        if (dialog || {([_plant] call _fnc_state) isEqualTo []}) exitWith {};
        life_plant_target = _plant;
        if !(createDialog "life_plant_menu") exitWith {};
        ["update"] call life_fnc_plantMenu;
        //Refresh while it's open; close it if the plant goes or the player walks away
        [] spawn {
            for "_i" from 0 to 1 step 0 do {
                uiSleep 0.5;
                if (isNull (findDisplay IDD)) exitWith {};
                if (isNull life_plant_target || {(player distance2D life_plant_target) > ((getNumber (missionConfigFile >> "Planting" >> "useDistance")) + 2)} || {!alive player}) exitWith {closeDialog 0;};
                ["update"] call life_fnc_plantMenu;
            };
        };
    };

    case "update": {
        private _display = findDisplay IDD;
        if (isNull _display) exitWith {};
        private _state = [life_plant_target] call _fnc_state;
        if (_state isEqualTo []) exitWith {closeDialog 0;};
        _state params ["_cfg","_age","_ready"];

        private _name = getText (_cfg >> "displayName");
        if (isLocalized _name) then {_name = localize _name;};
        private _readyText = if (_ready) then {format ["<t color='#3BFF5C'>%1</t>",localize "STR_Plant_Yes"]} else {format ["<t color='#FF5C5C'>%1</t>",localize "STR_Plant_No"]};
        (_display displayCtrl IDC_INFO) ctrlSetStructuredText parseText format [
            "<t size='0.95'>%1 %2<br/>%3 %4<br/>%5 %6<br/>%7 %8<br/>%9 %10</t>",
            localize "STR_Plant_Type",_name,
            localize "STR_Plant_GrowTime",[_age] call _fnc_time,
            localize "STR_Plant_HarvestTime",[getNumber (_cfg >> "growTime")] call _fnc_time,
            localize "STR_Plant_RotTime",[getNumber (_cfg >> "rotTime")] call _fnc_time,
            localize "STR_Plant_Ready",_readyText
        ];

        private _harvest = _display displayCtrl IDC_HARVEST;
        private _burn = _display displayCtrl IDC_BURN;
        switch (playerSide) do {
            case civilian: {
                _harvest ctrlShow true;
                _harvest ctrlEnable _ready;
                _burn ctrlShow true;
            };
            case west: {
                //Burn takes Harvest's place
                _harvest ctrlShow false;
                _burn ctrlSetPosition (ctrlPosition _harvest);
                _burn ctrlCommit 0;
                _burn ctrlShow ((getNumber (_cfg >> "illegal")) isEqualTo 1);
            };
            default {
                _harvest ctrlShow false;
                _burn ctrlShow false;
            };
        };
    };

    //[] = can harvest, or [stringtable key, text for %1] (param 2: the plant's config)
    case "canHarvest": {
        [_this param [2,configNull]] call _fnc_canHarvest
    };

    case "harvest": {
        private _plant = life_plant_target;
        private _state = [_plant] call _fnc_state;
        if (_state isEqualTo [] || {!(playerSide isEqualTo civilian)}) exitWith {};
        _state params ["_cfg","","_ready"];
        if (!_ready) exitWith {hint localize "STR_Plant_NotReady";};
        if (life_action_inUse || {life_plant_pending}) exitWith {hint localize "STR_NOTF_ActionDelay";};
        //Room for everything it can give (the most of each item, and the seed back)? If not: error, the plant is left alone
        private _why = [_cfg] call _fnc_canHarvest;
        if !(_why isEqualTo []) exitWith {
            private _msg = format [localize (_why select 0),_why select 1];
            hint _msg;
            [_msg,[1,0.25,0.25,1],5] call life_fnc_hudMessage;
        };
        closeDialog 0;
        [
            "STR_Plant_Harvesting",
            getNumber (_cfg >> "harvestTime"),
            [_plant,_cfg],
            {
                params ["_plant","_cfg"];
                if (isNull _plant) exitWith {hint localize "STR_Plant_Gone";};
                //Again: the inventory may have changed during the harvest
                private _why = ["canHarvest",objNull,_cfg] call life_fnc_plantMenu;
                if !(_why isEqualTo []) exitWith {
                    private _msg = format [localize (_why select 0),_why select 1];
                    hint _msg;
                    [_msg,[1,0.25,0.25,1],5] call life_fnc_hudMessage;
                };
                life_plant_pending = true;
                //Free inventory weight: the server checks the actual harvest fits before taking the plant
                [player,_plant,life_maxWeight - life_carryWeight] remoteExecCall ["TON_fnc_plantHarvest",RSERV];
                [] spawn {uiSleep 10; life_plant_pending = false;};
            }
        ] spawn life_fnc_plantProgress;
    };

    case "burn": {
        private _plant = life_plant_target;
        private _state = [_plant] call _fnc_state;
        if (_state isEqualTo []) exitWith {};
        _state params ["_cfg"];
        if !(playerSide in [civilian,west]) exitWith {};
        if (playerSide isEqualTo west && {!((getNumber (_cfg >> "illegal")) isEqualTo 1)}) exitWith {};
        if (life_action_inUse || {life_plant_pending}) exitWith {hint localize "STR_NOTF_ActionDelay";};
        closeDialog 0;
        [
            "STR_Plant_Burning",
            getNumber (_cfgAll >> "burnTime"),
            [_plant],
            {
                params ["_plant"];
                if (isNull _plant) exitWith {hint localize "STR_Plant_Gone";};
                life_plant_pending = true;
                [player,_plant] remoteExecCall ["TON_fnc_plantBurn",RSERV];
                [] spawn {uiSleep 10; life_plant_pending = false;};
            }
        ] spawn life_fnc_plantProgress;
    };
};
