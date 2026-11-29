#include "..\..\script_macros.hpp"
/*
    File: fn_wantedAddP.sqf
    Author:

    Description:
    Wanted menu "Add Charge": adds the crime selected on the right (2407)
    to the player selected on the left (2401), then refreshes the menu.
*/
if (!(playerSide isEqualTo west || {life_admin_wantedMode && {FETCH_CONST(life_adminlevel) >= 3}})) exitWith {hint localize "STR_Cop_wantedList_notCop";};
if (life_wanted_selected isEqualTo []) exitWith {hint localize "STR_Cop_wantedList_noPlayerSelected";};
if ((lbCurSel 2407) isEqualTo -1) exitWith {hint localize "STR_Cop_wantedList_noCrimeSelected";};

life_wanted_selected params ["_uid","_name"];
private _crime = lbData [2407,lbCurSel 2407];

if (life_admin_wantedMode) then {
    //Opened from the admin menu (fn_adminWanted.sqf): tell the whole server an admin did it
    [0,"STR_ANOTF_AdminSetWanted",true,[player getVariable ["realname",profileName],_name]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
} else {
    [1,"STR_Wanted_AddP",true,[_name,_crime,_uid]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};

if (life_HC_isActive) then {
    [_uid,_name,_crime] remoteExecCall ["HC_fnc_wantedAdd",HC_Life];
} else {
    [_uid,_name,_crime] remoteExecCall ["life_fnc_wantedAdd",RSERV];
};

//Give the database a moment, then show the new charge
[] spawn {uiSleep 1; ["refresh"] call life_fnc_wantedMenu;};
