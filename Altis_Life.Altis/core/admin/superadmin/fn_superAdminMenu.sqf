#include "..\..\..\script_macros.hpp"
/*
    File: fn_superAdminMenu.sqf

    Description:
    Opens the Super Admin Menu (admin level 5), from the admin menu's
    "Super Admin Menu" command: closes the admin menu and opens this one.
    Also runs as the dialog's onLoad to fill it: commands on the left
    (fn_saCommandList.sqf), the Online player list on the right
    (fn_saPlayerList.sqf), and a "select a player" message in the centre.

    Every server request it makes checks admin level 5 in the database.

    PARAMETERS:
        0: STRING - "open" (from the admin menu) or "" (dialog onLoad)
*/
#define MIN_ADMIN_LEVEL 4

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

if (_mode isEqualTo "open") exitWith {
    closeDialog 0;
    [] spawn {
        waitUntil {isNull (findDisplay 2900)}; //Not !dialog: the death screen may be open underneath
        createDialog "life_superadmin_menu";
    };
};

//onLoad
waitUntil {!isNull (findDisplay 3100)};
private _display = findDisplay 3100;

life_sa_selected = "";
life_sa_record = [];
life_sa_side = "civ";
//Refresh button (fn_adminReload.sqf): same side; the same player gets selected again (fn_saPlayerList.sqf)
private _reload = missionNamespace getVariable ["life_sa_reload",[]];
if !(_reload isEqualTo []) then {life_sa_side = _reload param [2,"civ"];};
life_sa_searchBy = "name";
(_display displayCtrl 3115) ctrlSetText localize "STR_SA_ByName";
["sides"] call life_fnc_saSetPanel;
["info"] call life_fnc_saSetPanel;
(_display displayCtrl 3103) ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_SA_SelectPlayer"];

[] call life_fnc_saCommandList;
[[_reload param [1,"online"],"online"] select (_reload isEqualTo [])] call life_fnc_saPlayerList;
