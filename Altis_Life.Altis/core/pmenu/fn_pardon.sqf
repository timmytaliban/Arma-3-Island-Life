#include "..\..\script_macros.hpp"
/*
    File: fn_pardon.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Wanted menu pardons, for the player selected on the left (2401):
        "charge" - Pardon Charge: removes ONE of the charge selected in the
                   centre list (2402), and its bounty.
        "all"    - Pardon All: clears every charge.
    Then refreshes the menu.

    PARAMETERS:
        0: STRING - "charge" or "all"
*/
disableSerialization;
params [["_mode","all",[""]]];

if (!(playerSide isEqualTo west || {life_admin_wantedMode && {FETCH_CONST(life_adminlevel) >= 3}})) exitWith {};
if (life_wanted_selected isEqualTo []) exitWith {hint localize "STR_Cop_wantedList_noPlayerSelected";};

life_wanted_selected params ["_uid","_name"];
private _adminName = player getVariable ["realname",profileName];

if (_mode isEqualTo "charge") then {
    private _code = lbData [2402,lbCurSel 2402];
    if (_code isEqualTo "") exitWith {hint localize "STR_Wanted_SelectCharge";};

    if (life_HC_isActive) then {
        [_uid,_code] remoteExecCall ["HC_fnc_wantedRemoveCrime",HC_Life];
    } else {
        [_uid,_code] remoteExecCall ["life_fnc_wantedRemoveCrime",RSERV];
    };

    if (life_admin_wantedMode) then {
        private _crime = "STR_Crime_" + _code;
        [4,"STR_ANOTF_AdminPardonedCharge",true,[_adminName,_name,[_code,localize _crime] select (isLocalized _crime)]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
    };
} else {
    if (life_HC_isActive) then {
        [_uid] remoteExecCall ["HC_fnc_wantedRemove",HC_Life];
    } else {
        [_uid] remoteExecCall ["life_fnc_wantedRemove",RSERV];
    };

    //Opened from the admin menu (fn_adminWanted.sqf): tell the whole server an admin did it
    if (life_admin_wantedMode) then {
        [4,"STR_ANOTF_AdminSetUnwanted",true,[_adminName,_name]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
    };
};

//Give the database a moment, then show the result
[] spawn {uiSleep 1; ["refresh"] call life_fnc_wantedMenu;};
