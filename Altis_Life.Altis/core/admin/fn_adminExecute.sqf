#include "..\..\script_macros.hpp"
/*
    File: fn_adminExecute.sqf

    Description:
    Runs the command selected in the Super Admin Menu's command list (3101),
    on double-click or Execute, and logs it ([ADMIN LOG], with the selected
    player's UID). Commands are defined in fn_adminCommandList.sqf.
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level (commands / panels check their own level)

disableSerialization;
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0;};

private _index = lbCurSel 3101;
if (_index isEqualTo -1) exitWith {hint localize "STR_Admin_NoCommand";};
private _code = lbData [3101,_index];
if (_code isEqualTo "") exitWith {};

private _name = life_sa_cmdNames param [_index,""];
call compile _code;

if !(_name isEqualTo "") then {
    private _target = if (life_sa_selected isEqualTo "") then {""} else {
        format ["%1 (%2)",life_sa_record param [0,"?"],life_sa_selected]
    };
    [_name,_target,"Super Admin Menu"] call life_fnc_adminLog;
};

if (!isNull (findDisplay 3100)) then {[] call life_fnc_adminCommandList;};
