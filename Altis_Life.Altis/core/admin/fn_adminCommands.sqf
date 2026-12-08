/*
    File: fn_adminCommands.sqf

    Description:
    The admin menu's commands, in sections and in the order they're listed.
    Used by the admin menu (fn_adminCommandList.sqf) and the Super Admin Menu
    (fn_saCommandList.sqf), which lists them all too.

    In the Super Admin Menu, commands that menu has its own (better: works
    offline, any side) version of use that instead: BLUFOR Blacklist, Set
    BLUFOR / INDEP Level, Manage Licenses, Virtual Items (Spawner / Manager).
    It also lists Debug Camera in Special (after Debug Menu) instead of Admin Powers.

    Each command:
        [Display name (STR_ key), Minimum admin level, Code to run (string), "Is on" condition (string) or "",
         (optional) Super Admin Menu code, (optional) Super Admin Menu "is on" condition]
    Commands that act on a player use the selected one (fn_adminTarget.sqf).

    PARAMETERS:
        0: BOOL - true = for the Super Admin Menu

    RETURNS:
        ARRAY - [[section header STR_ key, [[name, level, code, is on], ...]], ...]
*/
params [["_sa",false,[false]]];

private _sections = [
    ["STR_Admin_Header_Commands", [ //Player
        ["STR_Admin_HealPlayer", 1, "[] call life_fnc_adminHeal;", ""],
        ["STR_Admin_Freeze",     1, "[] call life_fnc_adminFreeze;", ""],
        ["STR_Admin_Restrain",   1, "[] call life_fnc_adminRestrain;", ""],
        ["STR_Admin_Jail",       1, "[""toggle""] call life_fnc_adminJail;", "life_admin_jailMode"],
        ["STR_Admin_Spectate",   1, "[] call life_fnc_adminSpectate;", ""],
        ["STR_Admin_TpToPlayer", 1, "[] call life_fnc_adminTpToPlayer;", ""],
        ["STR_Admin_TpHere",     1, "[] call life_fnc_adminTpHere;", ""],
        ["STR_Admin_Markers",    1, "[] spawn life_fnc_adminMarkers; closeDialog 0;", "life_markers"]
    ]],
    ["STR_Admin_Header_Powers", [
        ["STR_Admin_Invisible",  2, "[] call life_fnc_adminInvisible;", "isObjectHidden player"],
        ["STR_Admin_Teleport",   2, "[] call life_fnc_adminTeleport;", ""],
        ["STR_CP_AdminCmd",      getNumber (missionConfigFile >> "Checkpoints" >> "adminLevel"), "[""open""] call life_fnc_cpAdminRemove;", ""],
        ["STR_Admin_Fly",        2, "[] call life_fnc_adminFly;", "life_admin_fly"],
        ["STR_Admin_God",        2, "[] call life_fnc_adminGodMode;", "life_god"],
        ["STR_Admin_DebugCam",   2, "[] call life_fnc_adminDebugCam;", ""],
        ["STR_Admin_Esp",        2, "[""toggle""] call life_fnc_adminEsp;", "life_admin_espMode || {true in life_admin_esp}"]
    ]],
    ["STR_Admin_Header_Menus", [ //Menu
        ["STR_Admin_Blacklist",  1, "[""toggle""] call life_fnc_adminBlacklist;", "life_admin_blacklistMode",
            "[""toggle"",""blacklist""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""blacklist""}"],
        ["STR_Admin_Compensate", 1, "[""toggle""] call life_fnc_adminCompensate;", "life_admin_compMode"],
        ["STR_ESMS_Command",     1, "[""toggle""] call life_fnc_esmsPanel;", "life_admin_esmsMode"],
        ["STR_Admin_MsgCommand", 1, "[""toggle""] call life_fnc_adminMessage;", "life_admin_msgMode"],
        ["STR_Admin_KillLogs",   1, "[""toggle""] call life_fnc_adminKillLogs;", "life_admin_killLogsMode"],
        ["STR_Admin_SetCopLevel", 1, "[""toggle"",""cop""] call life_fnc_adminSetLevel;", "life_admin_levelMode isEqualTo ""cop""",
            "[""toggle"",""coplevel""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""coplevel""}"],
        ["STR_Admin_SetMedLevel", 1, "[""toggle"",""med""] call life_fnc_adminSetLevel;", "life_admin_levelMode isEqualTo ""med""",
            "[""toggle"",""medlevel""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""medlevel""}"],
        ["STR_Admin_Wanted",     1, "[] call life_fnc_adminWanted;", ""]
    ]],
    ["STR_Admin_Header_Special", [
        ["STR_Admin_Logs",       3, "[""toggle""] call life_fnc_adminLogs;", "life_admin_logsMode"],
        ["STR_Admin_Arsenal",    3, "[] call life_fnc_adminArsenal;", ""],
        ["STR_Admin_Debug",      3, "[] call life_fnc_adminDebugCon;", ""],
        ["STR_Admin_InfAmmo",    3, "[""ammo""] call life_fnc_adminSelfToggle;", "life_admin_infAmmo"],
        ["STR_Admin_NoRecoil",   3, "[""recoil""] call life_fnc_adminSelfToggle;", "life_admin_noRecoil"],
        ["STR_Admin_NoStamina",  3, "[""stamina""] call life_fnc_adminSelfToggle;", "life_admin_noStamina"],
        ["STR_Admin_Licenses",   3, "[""toggle""] call life_fnc_adminLicenses;", "life_admin_licenseMode",
            "[""toggle""] call life_fnc_saLicenses;", "life_sa_panel isEqualTo ""licenses"""],
        ["STR_Admin_VItems",     3, "[""toggle""] call life_fnc_adminVItems;", "life_admin_vitemsMode",
            "[""toggle""] call life_fnc_saSpawner;", "life_sa_panel isEqualTo ""spawner"""],
        ["STR_Admin_PItems",     3, "[""toggle""] call life_fnc_adminPlayerItems;", "life_admin_pitemsMode",
            "[""toggle""] call life_fnc_saItems;", "life_sa_panel isEqualTo ""items"""],
        ["STR_Admin_Environment",2, "[""toggle""] call life_fnc_adminEnvironment;", "life_admin_envMode"]
    ]]
];

//Super Admin Menu: its own version where it has one
if (_sa) then {
    {
        {
            if (count _x >= 6) then {_x set [2,_x select 4]; _x set [3,_x select 5];};
        } forEach (_x select 1);
    } forEach _sections;

    //Debug Camera goes in Special, right after Debug Menu
    private _powers = (_sections select 1) select 1;
    private _camIndex = _powers findIf {(_x select 0) isEqualTo "STR_Admin_DebugCam"};
    if (_camIndex > -1) then {
        private _cam = _powers deleteAt _camIndex;
        private _special = (_sections select 3) select 1;
        private _debugIndex = (_special findIf {(_x select 0) isEqualTo "STR_Admin_Debug"}) max 0;
        (_sections select 3) set [1,(_special select [0,_debugIndex + 1]) + [_cam] + (_special select [_debugIndex + 1])];
    };
};
{
    {_x resize 4;} forEach (_x select 1);
} forEach _sections;

_sections
