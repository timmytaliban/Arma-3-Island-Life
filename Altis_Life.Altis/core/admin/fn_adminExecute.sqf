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
private _target = objNull;
if (_section isEqualTo 0) then { //Commands act on the selected player
    private _data = lbData [2902,lbCurSel 2902];
    if !(_data isEqualTo "") then {_target = call compile format ["%1",_data];};
    if (isNil "_target") then {_target = objNull;};
};

call compile _code;

//Log it in the server RPT: "[ADMIN LOG] Admin: ... | Action: Heal Player | Target: ..."
//Toggles (Admin Powers) say ON / OFF, panels (Menus) say Opened / Closed
private _details = "";
if (!(_isOn isEqualTo "") && {_section in [1,2]}) then {
    private _on = call compile _isOn;
    _details = if (_section isEqualTo 1) then {["OFF","ON"] select _on} else {["Closed","Opened"] select _on};
};
if (_section isEqualTo 0 && {isNull _target}) then {_details = "No player selected";};
if !(_name isEqualTo "") then {[_name,_target,_details] call life_fnc_adminLog;};

//If the menu is still open, refresh the list so toggles (God Mode etc.) show their new colour
if (!isNull (findDisplay 2900)) then {[] call life_fnc_adminCommandList;};
