#include "..\..\script_macros.hpp"
/*
    File: fn_policeMenu.sqf

    Description:
    The Police Menu (police_menu.hpp), opened by cops from the player menu.

    PARAMETERS:
        0: STRING - "open"    Fill the command list and show the overview (dialog onLoad)
                    "execute" Run the command selected in the list
*/
disableSerialization;
params [["_mode","open",[""]]];

if !(playerSide isEqualTo west) exitWith {closeDialog 0;};

switch (_mode) do {
    case "open": {
        waitUntil {!isNull (findDisplay 9950)};
        ["info"] call life_fnc_policeSetPanel; //Start on the wide info panel (also fills the command list)
        ["overview"] call life_fnc_policePlaceholder;
    };

    case "execute": {
        private _index = lbCurSel 9951;
        if (_index isEqualTo -1) exitWith {hint localize "STR_Admin_NoCommand";};
        private _code = lbData [9951,_index];
        if (_code isEqualTo "") exitWith {};
        call compile _code;
    };
};
