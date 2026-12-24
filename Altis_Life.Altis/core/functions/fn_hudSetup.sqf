#include "..\..\script_macros.hpp"
/*
    File: fn_hudSetup.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Setups the hud for the player?
*/
disableSerialization;

cutRsc ["playerHUD", "PLAIN", 2, false];
[] call life_fnc_hudUpdate;

[] spawn
{
    private ["_dam"];
    for "_i" from 0 to 1 step 0 do {
        _dam = damage player;
        waitUntil {!((damage player) isEqualTo _dam)};
        [] call life_fnc_hudUpdate;
    };
};

//Emergency Status on the HUD: redraw when the server changes it (fn_esmsHud.sqf)
if (isNil "life_esms_eh") then {
    life_esms_eh = true;
    "life_esms" addPublicVariableEventHandler {[] call life_fnc_esmsHud; if (life_esms_panelOpen) then {["refresh"] call life_fnc_esmsPanel;};};
};
