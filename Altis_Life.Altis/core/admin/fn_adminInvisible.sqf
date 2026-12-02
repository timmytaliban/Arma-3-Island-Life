#include "..\..\script_macros.hpp"
/*
    File: fn_adminInvisible.sqf

    Description:
    Toggles the admin's invisibility. The server does the actual hiding
    (TON_fnc_adminInvisible in life_server) with hideObjectGlobal, so it works
    for every player, including ones who join later. The server checks the
    admin level in the database before hiding anyone.
*/
if (FETCH_CONST(life_adminlevel) < 2) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _hide = !(isObjectHidden player);
[player,_hide] remoteExec ["TON_fnc_adminInvisible",RSERV];

//The server replies by hiding/unhiding us; refresh the menu once it has, so the colour updates
[_hide] spawn {
    params ["_hide"];
    private _timeout = diag_tickTime + 5;
    waitUntil {(isObjectHidden player) isEqualTo _hide || {diag_tickTime > _timeout}};
    ["STR_Admin_Invisible",isObjectHidden player] call life_fnc_adminToggleMsg;
    if (!isNull (findDisplay 2900)) then {[] call life_fnc_adminCommandList;};
};
