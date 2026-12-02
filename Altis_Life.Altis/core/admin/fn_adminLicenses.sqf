#include "..\..\script_macros.hpp"
/*
    File: fn_adminLicenses.sqf

    Description:
    The admin menu's License Menu. Shows the selected player's licenses in
    the centre column: "Current Licenses" (ones they have) and "Available
    Licenses" (the rest for their side), each A-Z, for the side they're playing
    now. Select one and press Give / Remove.

    Licenses live on the player's own machine, so every request goes
    through the server (TON_fnc_adminLicense, which checks your admin
    level). The player's game makes the change, saves it, and sends its
    current licenses back (fn_adminLicenseList.sqf), which refreshes the list.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the license panel
                    "refresh" Ask the selected player for their licenses
                    "give"    Give the selected license
                    "remove"  Remove the selected license
*/
#define MIN_ADMIN_LEVEL 3

disableSerialization;
params [["_mode","",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _list = _display displayCtrl 2919;
private _target = [] call life_fnc_adminTarget; //Selected player (admin menu list, or the Super Admin Menu's if that's open)

switch (_mode) do {
    case "toggle": {
        if (life_admin_licenseMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["licenses"] call life_fnc_adminSetPanel;
        ["refresh"] call life_fnc_adminLicenses;
    };

    case "refresh": {
        lbClear _list;
        life_admin_licTarget = _target;
        if (isNull _target) exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};

        //Always the side they're playing (other sides: the Super Admin Menu's License Menu)
        life_admin_licSide = switch (side _target) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};};
        _list lbAdd localize "STR_Admin_LicenseLoading";
        [player,_target,"query","",life_admin_licSide] remoteExec ["TON_fnc_adminLicense",RSERV];
    };

    case "give";
    case "remove": {
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        private _index = lbCurSel _list;
        private _license = if (_index < 0) then {""} else {_list lbData _index};
        if (_license isEqualTo "") exitWith {hint localize "STR_Admin_LicenseNone";};

        //lbValue: 1 = they have it, 0 = they don't
        private _owned = (_list lbValue _index) isEqualTo 1;
        if (_mode isEqualTo "give" && _owned) exitWith {hint localize "STR_Admin_LicenseAlreadyHas";};
        if (_mode isEqualTo "remove" && !_owned) exitWith {hint localize "STR_Admin_LicenseDoesntHave";};

        life_admin_licTarget = _target;
        [player,_target,_mode,_license,life_admin_licSide] remoteExec ["TON_fnc_adminLicense",RSERV];
    };
};
