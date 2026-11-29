#include "..\..\script_macros.hpp"
/*
    File: fn_adminExecute.sqf

    Description:
    Runs the command selected in the admin menu's command list (idc 2912).
    Called when a command is double-clicked or the Execute button is pressed.
    The commands themselves are defined in fn_adminCommandList.sqf, and each
    one still checks the admin level on its own.
*/
disableSerialization;
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0;};

private _index = lbCurSel 2912;
if (_index isEqualTo -1) exitWith {hint localize "STR_Admin_NoCommand";};

private _code = lbData [2912,_index];
if (_code isEqualTo "") exitWith {};

call compile _code;

//If the menu is still open, refresh the list so toggles (God Mode etc.) show their new colour
if (!isNull (findDisplay 2900)) then {[] call life_fnc_adminCommandList;};
