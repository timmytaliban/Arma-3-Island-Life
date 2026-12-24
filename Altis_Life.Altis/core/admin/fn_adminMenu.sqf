#include "..\..\script_macros.hpp"
/*
    File: fn_adminMenu.sqf

    Description:
    The Admin Menu (dialog life_admin_menu; every admin level, it replaced the old
    admin menu). Runs as the dialog's onLoad to fill it: commands on the left for the
    admin's level (fn_adminCommandList.sqf), the Online player list on the right
    (fn_adminPlayerList.sqf), and a "select a player" message in the centre.

    Every server request it makes checks the admin level in the database.

    PARAMETERS:
        0: STRING - "open" (from the admin menu) or "" (dialog onLoad)
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level (commands / panels check their own level)
#define FULL_LEVEL 3      //"All" player list and the side dropdown

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

//onLoad
waitUntil {!isNull (findDisplay 3100)};
private _display = findDisplay 3100;

life_sa_selected = "";
life_sa_record = [];
life_sa_side = "civ";
//Refresh button (fn_adminReload.sqf): same side; the same player gets selected again (fn_adminPlayerList.sqf)
private _reload = missionNamespace getVariable ["life_sa_reload",[]];
if !(_reload isEqualTo []) then {life_sa_side = _reload param [2,"civ"];};
life_sa_searchBy = "name";
(_display displayCtrl 3115) ctrlSetText localize "STR_SA_ByName";
["sides"] call life_fnc_adminMenuPanel;
["info"] call life_fnc_adminMenuPanel;
(_display displayCtrl 3103) ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_SA_SelectPlayer"];

//Admin level 3+: the "All" player list (every saved player) and picking the side in the title bar.
//Below that, "All" is greyed out and the side follows the selected player's (fn_adminPlayerInfo.sqf)
private _full = FETCH_CONST(life_adminlevel) >= FULL_LEVEL;
(_display displayCtrl 3106) ctrlEnable _full;
(_display displayCtrl 3110) ctrlEnable _full;

[] call life_fnc_adminCommandList;
private _listMode = [_reload param [1,"online"],"online"] select (_reload isEqualTo []);
if (!_full) then {_listMode = "online";};
[_listMode] call life_fnc_adminPlayerList;
