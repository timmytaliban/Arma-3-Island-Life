#include "..\..\script_macros.hpp"
/*
    File: fn_adminLicenses.sqf

    Description:
    The Super Admin Menu's License Menu (centre): the selected player's
    licenses for the side picked in the title bar dropdown, "Current" and
    "Available" (A-Z). Select one and press Give / Remove.
    Works online and offline (TON_fnc_adminPlayerEdit): if they're online and
    playing that side their game changes it; otherwise it's saved in the
    database for next time they play that side. The list comes back to
    fn_adminPanelData.sqf.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Load the selected player's licenses for the side picked
                    "give" / "remove"  The selected license
*/
#define MIN_ADMIN_LEVEL 3 //Same as its command (fn_adminCommands.sqf)

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3120;

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "licenses") exitWith {["info"] call life_fnc_adminMenuPanel;};
        ["licenses"] call life_fnc_adminMenuPanel;
        ["refresh"] call life_fnc_adminLicenses;
    };

    case "refresh": {
        lbClear _list;
        if (life_sa_selected isEqualTo "") exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};
        _list lbAdd localize "STR_Admin_LicenseLoading";
        [player,life_sa_selected,life_sa_side,"licenses",[]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "give";
    case "remove": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        private _index = lbCurSel _list;
        private _license = if (_index < 0) then {""} else {_list lbData _index};
        if (_license isEqualTo "") exitWith {hint localize "STR_Admin_LicenseNone";};

        //lbValue: 1 = they have it, 0 = they don't
        private _owned = (_list lbValue _index) isEqualTo 1;
        if (_mode isEqualTo "give" && _owned) exitWith {hint localize "STR_Admin_LicenseAlreadyHas";};
        if (_mode isEqualTo "remove" && !_owned) exitWith {hint localize "STR_Admin_LicenseDoesntHave";};

        [player,life_sa_selected,life_sa_side,["licenseRemove","licenseGive"] select (_mode isEqualTo "give"),[_license]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };
};
