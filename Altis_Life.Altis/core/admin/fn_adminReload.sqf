/*
    File: fn_adminReload.sqf

    Description:
    The refresh button in the admin menu's title bar (next to the X): closes the
    menu and opens it again, so everything in it is loaded fresh (player list,
    player info, commands). Keeps the selected player, the Online / All list and
    the side picked (picked up by fn_adminMenu.sqf / fn_adminPlayerList.sqf).
    Must be spawned.
*/
if (isNull (findDisplay 3100)) exitWith {};

life_sa_reload = [life_sa_selected,life_sa_listMode,life_sa_side];

closeDialog 0;
waitUntil {isNull (findDisplay 3100)}; //Not !dialog: the death screen may be open underneath
createDialog "life_admin_menu";
