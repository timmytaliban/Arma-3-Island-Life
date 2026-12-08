/*
    File: fn_adminReload.sqf

    Description:
    The refresh button in the admin menu's / Super Admin Menu's title bar (next to
    the X): closes the menu that's open and opens it again, so everything in it is
    loaded fresh (player list, player info, commands). Keeps the selected player
    (and in the Super Admin Menu the Online / All list and the side picked).
    Must be spawned.
*/
private _sa = !isNull (findDisplay 3100);
private _admin = !isNull (findDisplay 2900);
if (!_sa && {!_admin}) exitWith {};

if (_sa) then {
    //Picked up by fn_superAdminMenu.sqf (onLoad) / fn_saPlayerList.sqf
    life_sa_reload = [life_sa_selected,life_sa_listMode,life_sa_side];
} else {
    life_admin_reloadSel = lbData [2902,lbCurSel 2902]; //Picked up by fn_adminMenu.sqf
};

closeDialog 0;
waitUntil {isNull (findDisplay ([2900,3100] select _sa))}; //Not !dialog: the death screen may be open underneath
createDialog (["life_admin_menu","life_superadmin_menu"] select _sa);
