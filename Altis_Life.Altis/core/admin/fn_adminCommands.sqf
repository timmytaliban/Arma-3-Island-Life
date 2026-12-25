/*
    File: fn_adminCommands.sqf

    Description:
    EVERY admin menu command, in sections, in the order they're listed (A-Z by English
    name within each section). The command list (fn_adminCommandList.sqf) shows the ones
    the admin's level allows; sections with none aren't shown.

    Each command:
        [Display name (STR_ key), Minimum admin level, Code to run (string), "Is on" condition (string) or ""]
    "Is on": the command shows green while it's true (its panel is open, or it's toggled on).
    Commands that act on a player use the selected one (fn_adminTarget.sqf; UID in life_sa_selected).
    The code runs when the command is double-clicked or Execute is pressed (fn_adminExecute.sqf, which logs it).

    Changing a level: most commands' scripts (and the server, where it's involved) check the level
    again, so change it there too:
        Remove Checkpoints          config\Config_Checkpoints.hpp adminLevel (used here, in fn_cpAdminRemove.sqf and the server)
        Set BLUFOR / INDEP Level, BLUFOR Blacklist, Manage Licenses, Virtual Items (Spawner / Manager),
        Manage Houses / Vehicles, Set Cash / Bank, Set Admin Level   life_server fn_adminPlayerEdit.sqf
        Manage Gangs                life_server fn_adminGangs.sqf
        Others                      the MIN_ADMIN_LEVEL in the command's own script (e.g. fn_adminSpawner.sqf)

    RETURNS:
        ARRAY - [[section header STR_ key, [[name, level, code, is on], ...]], ...]
*/
#define EDIT_ON(MODE) "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo """ + MODE + """}"
#define PANEL_ON(NAME) "life_sa_panel isEqualTo """ + NAME + """"

[
    ["STR_Admin_Header_Commands", [ //Player Commands
        ["STR_Admin_Freeze",      1, "[] call life_fnc_adminFreeze;", ""],
        ["STR_Admin_HealPlayer",  1, "[] call life_fnc_adminHeal;", ""],
        ["STR_Admin_Jail",        1, "[""toggle""] call life_fnc_adminJail;", "life_admin_jailMode"],
        ["STR_Admin_Markers",     1, "[] spawn life_fnc_adminMarkers; closeDialog 0;", "life_markers"],
        ["STR_Admin_Restrain",    1, "[] call life_fnc_adminRestrain;", ""],
        ["STR_Admin_Spectate",    1, "[] call life_fnc_adminSpectate;", ""],
        ["STR_Admin_TpHere",      1, "[] call life_fnc_adminTpHere;", ""],
        ["STR_Admin_TpToPlayer",  1, "[] call life_fnc_adminTpToPlayer;", ""]
    ]],
    ["STR_Admin_Header_AdminCmds", [ //Admin Commands
        ["STR_Admin_MsgCommand",  1, "[""toggle""] call life_fnc_adminMessage;", "life_admin_msgMode"],
        ["STR_Admin_Blacklist",   1, "[""toggle"",""blacklist""] call life_fnc_adminEdit;", EDIT_ON("blacklist")],
        ["STR_ESMS_Command",      1, "[""toggle""] call life_fnc_esmsPanel;", "life_admin_esmsMode"],
        ["STR_CP_AdminCmd",       getNumber (missionConfigFile >> "Checkpoints" >> "adminLevel"), "[""open""] call life_fnc_cpAdminRemove;", ""],
        ["STR_Admin_SetCopLevel", 1, "[""toggle"",""coplevel""] call life_fnc_adminEdit;", EDIT_ON("coplevel")],
        ["STR_Admin_SetMedLevel", 1, "[""toggle"",""medlevel""] call life_fnc_adminEdit;", EDIT_ON("medlevel")],
        ["STR_Admin_Wanted",      1, "[] call life_fnc_adminWanted;", ""]
    ]],
    ["STR_Admin_Header_Powers", [ //Admin Powers
        ["STR_Admin_Arsenal",     3, "[] call life_fnc_adminArsenal;", ""],
        ["STR_Admin_Esp",         2, "[""toggle""] call life_fnc_adminEsp;", "life_admin_espMode || {true in life_admin_esp}"],
        ["STR_Admin_Fly",         2, "[] call life_fnc_adminFly;", "life_admin_fly"],
        ["STR_Admin_God",         2, "[] call life_fnc_adminGodMode;", "life_god"],
        ["STR_Admin_InfAmmo",     3, "[""ammo""] call life_fnc_adminSelfToggle;", "life_admin_infAmmo"],
        ["STR_Admin_Invisible",   2, "[] call life_fnc_adminInvisible;", "isObjectHidden player"],
        ["STR_Admin_NoRecoil",    3, "[""recoil""] call life_fnc_adminSelfToggle;", "life_admin_noRecoil"],
        ["STR_Admin_NoStamina",   3, "[""stamina""] call life_fnc_adminSelfToggle;", "life_admin_noStamina"],
        ["STR_Admin_Teleport",    2, "[] call life_fnc_adminTeleport;", ""]
    ]],
    ["STR_Admin_Header_Menus", [ //Admin Menu
        ["STR_Admin_Logs",        3, "[""toggle""] call life_fnc_adminLogs;", "life_admin_logsMode"],
        ["STR_Admin_Compensate",  1, "[""toggle""] call life_fnc_adminCompensate;", "life_admin_compMode"],
        ["STR_Admin_DebugCam",    2, "[] call life_fnc_adminDebugCam;", ""],
        ["STR_Admin_Debug",       3, "[] call life_fnc_adminDebugCon;", ""],
        ["STR_Admin_KillLogs",    1, "[""toggle""] call life_fnc_adminKillLogs;", "life_admin_killLogsMode"],
        ["STR_Admin_Licenses",    3, "[""toggle""] call life_fnc_adminLicenses;", PANEL_ON("licenses")],
        ["STR_Police_Cmd_Logs",   1, "[""toggle"",true] call life_fnc_policeLogs;", "life_admin_policeLogsMode"],
        ["STR_Admin_PItems",      3, "[""toggle""] call life_fnc_adminPlayerItems;", PANEL_ON("items")],
        ["STR_Admin_VItems",      2, "[""toggle""] call life_fnc_adminSpawner;", PANEL_ON("spawner")],
        ["STR_Admin_Environment", 2, "[""toggle""] call life_fnc_adminEnvironment;", "life_admin_envMode"]
    ]],
    ["STR_SA_Header_Player", [ //Super Admin: the player selected on the right, online or offline, and the server
        ["STR_SA_ManageGangs",    4, "[""toggle""] call life_fnc_adminGangs;", PANEL_ON("gangs")],
        ["STR_SA_ManageHouses",   4, "[""toggle""] call life_fnc_adminHouses;", PANEL_ON("houses")],
        ["STR_SA_ManageVehicles", 4, "[""toggle""] call life_fnc_adminVehicles;", PANEL_ON("vehicles")],
        ["STR_SA_SetAdminLevel",  5, "[""toggle"",""adminlevel""] call life_fnc_adminEdit;", EDIT_ON("adminlevel")],
        ["STR_SA_SetBank",        4, "[""toggle"",""bank""] call life_fnc_adminEdit;", EDIT_ON("bank")],
        ["STR_SA_SetCash",        4, "[""toggle"",""cash""] call life_fnc_adminEdit;", EDIT_ON("cash")]
    ]]
]
