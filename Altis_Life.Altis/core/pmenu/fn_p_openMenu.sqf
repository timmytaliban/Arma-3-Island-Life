#include "..\..\script_macros.hpp"
/*
    File: fn_p_openMenu.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Opens the players virtual inventory menu
*/
if (!alive player || dialog) exitWith {}; //Prevent them from opening this for exploits while dead.
createDialog "playerSettings";
[] call life_fnc_hudUpdate; //Health / hunger / thirst up to date while the menu is open
[] spawn life_fnc_buffTooltips; //Hover the buff icons by the HUD to see what they are
disableSerialization;

switch (playerSide) do {
    case west: {
        ctrlShow[2011,false];
    };

    case civilian: {
        ctrlShow[2012,false];
    };

    case independent: {
        ctrlShow[2012,false];
        ctrlShow[2011,false];
    };
};

if (FETCH_CONST(life_adminlevel) < 1) then {
    ctrlShow[2021,false];
};

if (ITEM_VALUE("cellphone") < 1 && {FETCH_CONST(life_adminlevel) < 1}) then {
    ctrlShow[2024,false];
};

[] call life_fnc_p_updateMenu;
