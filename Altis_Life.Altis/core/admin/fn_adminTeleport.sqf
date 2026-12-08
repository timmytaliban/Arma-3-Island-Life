#include "..\..\script_macros.hpp"
/*
    File: fn_adminTeleport.sqf
    Author: ColinM9991
    Credits: To original script author(s)
    Description:
    Teleport to chosen position. Opens the map; clicking on it teleports you
    (fn_teleport.sqf). Closing the map without clicking cancels the teleport.
*/
if (FETCH_CONST(life_adminlevel) < 2) exitWith {closeDialog 0;};

closeDialog 0;

life_admin_tpPending = true; //Set back to false by fn_teleport.sqf once you've teleported
openMap [true, false];
onMapSingleClick "[_pos select 0, _pos select 1, _pos select 2] call life_fnc_teleport; true"; //Must return a bool (true = no default map click)
hint localize "STR_ANOTF_TeleportSelect";

//Cancel if the map is closed before a spot is picked
[] spawn {
    private _timeout = diag_tickTime + 5;
    waitUntil {visibleMap || {diag_tickTime > _timeout}};
    waitUntil {!visibleMap};

    if (life_admin_tpPending) then {
        life_admin_tpPending = false;
        onMapSingleClick "";
        hint localize "STR_ANOTF_TeleportCancelled";
    };
};
