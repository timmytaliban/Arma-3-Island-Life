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

//For the log: which section, its name, and its on / off condition (fn_adminCommandList.sqf)
(life_admin_cmdMeta param [_index,[-1,"",""]]) params ["_section","_name","_isOn"];
//Commands that act on the selected player (the Player section, except Markers)
private _targeted = _section isEqualTo 0 && {!(_name isEqualTo "STR_Admin_Markers")};
private _target = if (_targeted) then {[] call life_fnc_adminTarget} else {objNull};

call compile _code;

//Log it in the server RPT: "[ADMIN LOG] Admin: ... | Action: Heal | Target: ..."
//On / off toggles say ON / OFF, panels say Opened / Closed
private _toggles = ["STR_Admin_Markers","STR_Admin_Invisible","STR_Admin_Fly","STR_Admin_God","STR_Admin_InfAmmo","STR_Admin_NoRecoil","STR_Admin_NoStamina"];
private _details = "";
if !(_isOn isEqualTo "") then {
    private _on = call compile _isOn;
    _details = if (_name in _toggles) then {["OFF","ON"] select _on} else {["Closed","Opened"] select _on};
};
if (_targeted && {isNull _target}) then {_details = "No player selected";};
if !(_name isEqualTo "") then {[_name,_target,_details] call life_fnc_adminLog;};

//If the menu is still open, refresh the list so toggles (God Mode etc.) show their new colour
if (!isNull (findDisplay 2900)) then {[] call life_fnc_adminCommandList;};
