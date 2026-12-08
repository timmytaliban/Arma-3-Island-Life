#include "..\..\script_macros.hpp"
/*
    File: fn_adminEsp.sqf

    Description:
    The admin menu's ESP panel (centre column) and the ESP itself: labels
    drawn in the 3D world, seen through walls and terrain, each with a dot
    and its distance. Only you see them. Stays on after you close the menu.

        Players        Green   Their name, on the centre of their body   (not you)
        Vehicles       Blue    "Vehicle (Hatchback)", on the middle of the vehicle
                               (cars, air, boats, static weapons)
        Objects        Yellow  Gear on the ground: what's in it, e.g. "MX 6.5 mm, Combat Fatigues +2"
                               (ground weapon holders, incl. what's left when someone dies)
                       Orange  Police checkpoint items: "Checkpoint: Road Cone (by Name)"
        Virtual Items  Pink    Item name and quantity (dropped on the ground)

    Distance: slider or typed in (50 - 4000 m), measured from the camera
    (so it also works from the Debug Camera / Spectate).

    How it works: a loop rebuilds the list of what to show once a second
    (life_admin_espCache), and a Draw3D handler draws that list every frame.
    Both run only while at least one type is ticked.

    PARAMETERS:
        0: STRING - "toggle"   Open / close the panel
                    "check"    Checkbox changed (1: NUMBER - 0 players, 1 vehicles, 2 objects, 3 virtual items; 2: BOOL - on)
                    "slider"   Distance slider moved (1: NUMBER - metres)
                    "set"      Use the distance typed in the box
                    "alloff"   Untick everything (ESP off)
*/
#define MIN_ADMIN_LEVEL 2
#define MIN_DIST 50
#define MAX_DIST 4000
#define CHECK_IDCS [2976,2978,2980,2982]

disableSerialization;
params [["_mode","",[""]],["_value",0,[0]],["_on",false,[false]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};
private _display = ([] call life_fnc_adminDisplay);

//Starts / stops the scan loop and the Draw3D handler to match the checkboxes
private _fnc_update = {
    private _any = true in life_admin_esp;

    if (_any) then {
        if (isNil "life_admin_espEH") then {
            life_admin_espEH = addMissionEventHandler ["Draw3D",{
                private _origin = positionCameraToWorld [0,0,0];
                private _max = life_admin_espDist;
                {
                    _x params ["_obj","_colour","_label","_height"];
                    if (!isNull _obj) then {
                        private _dist = _obj distance _origin;
                        if (_dist <= _max) then {
                            //Height -1 = at the unit's eyes (players), following their animation like the name tags
                            private _pos = _obj modelToWorldVisual [0,0,_height max 0];
                            if (_height < 0) then {_pos set [2,(ASLToAGL (eyePos _obj)) select 2];};
                            drawIcon3D [
                                "\A3\ui_f\data\map\markers\military\dot_CA.paa", _colour,
                                _pos, 0.4, 0.4, 0,
                                format ["%1 [%2m]",_label,round _dist], 1, 0.032, "RobotoCondensed", "right"
                            ];
                        };
                    };
                } forEach life_admin_espCache;
            }];
        };

        if (isNil "life_admin_espScan" || {scriptDone life_admin_espScan}) then {
            life_admin_espScan = [] spawn {
                //Name of what's in a ground weapon holder: "MX 6.5 mm, Combat Fatigues +2"
                private _fnc_holderLabel = {
                    params ["_holder"];
                    private _names = [];
                    {
                        _x params ["_classes","_cfg"];
                        {
                            private _name = getText (configFile >> _cfg >> _x >> "displayName");
                            _names pushBack ([_x,_name] select !(_name isEqualTo ""));
                        } forEach _classes;
                    } forEach [
                        [weaponCargo _holder,"CfgWeapons"],
                        [itemCargo _holder,"CfgWeapons"],       //Uniforms, vests, helmets, attachments, ...
                        [backpackCargo _holder,"CfgVehicles"],
                        [magazineCargo _holder,"CfgMagazines"]
                    ];
                    if (_names isEqualTo []) exitWith {""}; //Empty holder
                    private _label = (_names select [0,2]) joinString ", ";
                    if (count _names > 2) then {_label = format ["%1 +%2",_label,(count _names) - 2];};
                    _label
                };

                while {true in life_admin_esp} do {
                    private _origin = positionCameraToWorld [0,0,0];
                    private _max = life_admin_espDist;
                    life_admin_esp params ["_players","_vehicles","_objects","_vItems"];
                    private _cache = [];

                    //Players (green), on the centre of the body
                    if (_players) then {
                        {
                            if (alive _x && {!(_x isEqualTo player)} && {!(_x isKindOf "HeadlessClient_F")} && {(_x distance _origin) <= _max}) then {
                                _cache pushBack [_x,[0.2,1,0.2,1],_x getVariable ["realname",name _x],-1]; //At their eyes (-1, see the Draw3D handler)
                            };
                        } forEach allPlayers;
                    };

                    //Vehicles (blue): "Vehicle (Hatchback)", on the middle of the vehicle
                    if (_vehicles) then {
                        {
                            if (alive _x && {_x isKindOf "AllVehicles"} && {!(_x isKindOf "Man")} && {(_x distance _origin) <= _max}) then {
                                private _name = getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName");
                                if (_name isEqualTo "") then {_name = typeOf _x;};
                                _cache pushBack [_x,[0.3,0.6,1,1],format [localize "STR_Admin_EspVehicleLabel",_name],0];
                            };
                        } forEach vehicles;
                    };

                    //Objects (yellow): gear on the ground (dropped weapons, uniforms, ...: ground weapon holders, and the ones left when someone dies)
                    if (_objects) then {
                        //Weapon holders can turn up in different lists depending on how they were made
                        //(dropped from the inventory, left on death, spawned by script), so check them all
                        private _holders = (vehicles select {_x isKindOf "WeaponHolder" || {_x isKindOf "WeaponHolderSimulated"}})
                            + (allMissionObjects "WeaponHolder") + (allMissionObjects "WeaponHolderSimulated");
                        _holders = _holders arrayIntersect _holders; //Remove duplicates
                        {
                            if (!isNull _x && {(_x distance _origin) <= _max}) then {
                                private _label = [_x] call _fnc_holderLabel;
                                if !(_label isEqualTo "") then {_cache pushBack [_x,[1,0.9,0.2,1],_label,0];};
                            };
                        } forEach _holders;

                        //Police Checkpoint Builder items (orange): "Checkpoint: Road Cone (by Name)"
                        {
                            if (!isNull _x && {(_x distance _origin) <= _max}) then {
                                (_x getVariable ["life_cp",["","?","?"]]) params ["","_by","_cpName"];
                                _cache pushBack [_x,[1,0.6,0.15,1],format [localize "STR_Admin_EspCheckpoint",_cpName,_by],0.5];
                            };
                        } forEach (missionNamespace getVariable ["life_cp_objects",[]]);
                    };

                    //Virtual items (pink): dropped Altis Life items (objects with an "item" variable)
                    if (_vItems) then {
                        {
                            private _item = _x getVariable ["item",""];
                            if (_item isEqualType [] && {count _item >= 2} && {(_x distance _origin) <= _max}) then {
                                _item params [["_class","",[""]],["_qty",0,[0]]];
                                private _label = if (_class isEqualTo "money") then {
                                    format ["%1 $%2",localize "STR_Admin_EspCash",[_qty] call life_fnc_numberText]
                                } else {
                                    private _name = M_CONFIG(getText,"VirtualItems",_class,"displayName");
                                    if (isLocalized _name) then {_name = localize _name;};
                                    if (_name isEqualTo "") then {_name = _class;};
                                    format ["%1 x%2",_name,_qty]
                                };
                                _cache pushBack [_x,[1,0.4,0.85,1],_label,0.2];
                            };
                        } forEach (allMissionObjects "All");
                    };

                    life_admin_espCache = _cache;
                    uiSleep 1;
                };
                life_admin_espCache = [];
            };
        };
    } else {
        if (!isNil "life_admin_espEH") then {removeMissionEventHandler ["Draw3D",life_admin_espEH]; life_admin_espEH = nil;};
        life_admin_espCache = []; //The scan loop ends by itself
    };
};

//Distance box + slider show the current distance
private _fnc_showDist = {
    if (isNull _display) exitWith {};
    (_display displayCtrl 2985) sliderSetPosition life_admin_espDist;
    (_display displayCtrl 2986) ctrlSetText str life_admin_espDist;
};

switch (_mode) do {
    case "toggle": {
        if (isNull _display) exitWith {};
        if (life_admin_espMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["esp"] call life_fnc_adminSetPanel;

        {(_display displayCtrl _x) cbSetChecked (life_admin_esp select _forEachIndex);} forEach CHECK_IDCS;
        private _slider = _display displayCtrl 2985;
        _slider sliderSetRange [MIN_DIST,MAX_DIST];
        _slider sliderSetSpeed [50,500];
        call _fnc_showDist;
    };

    case "check": {
        if (_value < 0 || {_value > 3}) exitWith {};
        life_admin_esp set [_value,_on];
        ["STR_Admin_Esp",objNull,format ["%1 %2",["Players","Vehicles","Objects","Virtual Items"] select _value,["OFF","ON"] select _on]] call life_fnc_adminLog;
        call _fnc_update;
        [] call life_fnc_adminCommandList; //Green while ESP is on
    };

    case "slider": {
        life_admin_espDist = (round (_value / 50)) * 50 max MIN_DIST min MAX_DIST;
        if !(isNull _display) then {(_display displayCtrl 2986) ctrlSetText str life_admin_espDist;};
    };

    case "set": {
        if (isNull _display) exitWith {};
        private _text = ctrlText (_display displayCtrl 2986);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        life_admin_espDist = (round (parseNumber _text)) max MIN_DIST min MAX_DIST;
        call _fnc_showDist;
    };

    case "alloff": {
        life_admin_esp = [false,false,false,false];
        ["STR_Admin_Esp",objNull,"All OFF"] call life_fnc_adminLog;
        call _fnc_update;
        if !(isNull _display) then {{(_display displayCtrl _x) cbSetChecked false;} forEach CHECK_IDCS;};
        [] call life_fnc_adminCommandList;
    };
};
