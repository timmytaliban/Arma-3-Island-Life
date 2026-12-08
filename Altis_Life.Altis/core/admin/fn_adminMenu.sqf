#include "..\..\script_macros.hpp"
/*
    File: fn_adminMenu.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Opens the admin menu. Fills the command list (left) through
    fn_adminCommandList.sqf, and the player list (right) with everyone online.
*/
private ["_list","_side"];
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0;};

disableSerialization;

waitUntil {!isNull (findDisplay 2900)};
_list = CONTROL(2900,2902);
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0;};

//Start on the player info panel (Virtual Items / License panels hidden)
["info"] call life_fnc_adminSetPanel;

//Super Admin Menu button in the title bar: admin level 5 only
CONTROL(2900,3004) ctrlShow (FETCH_CONST(life_adminlevel) >= 4); //Super Admin Menu level (fn_superAdminMenu.sqf)

//Commands
[] call life_fnc_adminCommandList;

//Players
lbClear _list;

{
    _side = switch (side group _x) do {case west: {"Cop"}; case civilian: {"Civ"}; case independent: {"Medic"}; default {"Unknown"};}; //side group: a dead unit's own side is civilian
    _list lbAdd format ["%1 - %2%3", _x getVariable ["realname",name _x],_side,["",format [" (%1)",localize "STR_Admin_Dead"]] select !(alive _x)];
    _list lbSetdata [(lbSize _list)-1,str(_x)];
} forEach (allPlayers - entities "HeadlessClient_F"); //Not playableUnits: that leaves out dead players (death / waiting for revive screen)

//Refresh button (fn_adminReload.sqf): select the player who was selected before
if !((missionNamespace getVariable ["life_admin_reloadSel",""]) isEqualTo "") then {
    for "_i" from 0 to ((lbSize _list) - 1) do {
        if ((_list lbData _i) isEqualTo life_admin_reloadSel) exitWith {_list lbSetCurSel _i;};
    };
    life_admin_reloadSel = "";
};
