#include "..\..\script_macros.hpp"
/*
    File: fn_adminCommandList.sqf

    Description:
    Fills (or refreshes) the admin menu's command list (idc 2912) with the
    commands available at the player's life_adminlevel, grouped under
    three section headers (Commands: act on the selected player; Admin Powers:
    affect yourself; Menus: open a centre
    panel or their own window). Keep each section in A-Z order of the English
    names (stringtable.xml). Toggles that are switched on (God Mode, Invisible,
    Markers) are shown in green. Keeps the current selection when refreshing.

    To add a command, add a line to a section below:
        [Display name (STR_ key or text), Minimum admin level, Code to run (string), "Is on" condition (string) or ""]
    The code runs when the command is double-clicked or Execute is pressed
    (see fn_adminExecute.sqf). Commands that act on a player read the
    selection from the player list (idc 2902) themselves.
    Section headers have no code, so they do nothing when executed.
*/
disableSerialization;

private _cmdList = CONTROL(2900,2912);
if (isNull _cmdList) exitWith {};
private _level = FETCH_CONST(life_adminlevel);

private _sections = [
    //Commands: run straight away on the player selected on the right
    ["STR_Admin_Header_Commands", [
        ["STR_Admin_Freeze",     4, "[] call life_fnc_adminFreeze;", ""],
        ["STR_Admin_GetID",      1, "[] call life_fnc_adminGetID;", ""],
        ["STR_Admin_HealPlayer", 3, "[] call life_fnc_adminHeal;", ""],
        ["STR_Admin_Kill",       4, "[] call life_fnc_adminKill;", ""],
        ["STR_Admin_Restrain",   3, "[] call life_fnc_adminRestrain;", ""],
        ["STR_Admin_Spectate",   3, "[] call life_fnc_adminSpectate;", ""],
        ["STR_Admin_TpHere",     4, "[] call life_fnc_adminTpHere;", ""],
        ["STR_Admin_TpToPlayer", 3, "[] call life_fnc_adminTpToPlayer;", ""]
    ]],
    //Admin Powers: affect yourself
    ["STR_Admin_Header_Powers", [
        ["STR_Admin_Fly",        4, "[] call life_fnc_adminFly;", "life_admin_fly"],
        ["STR_Admin_God",        4, "[] call life_fnc_adminGodMode;", "life_god"],
        ["STR_Admin_HealSelf",   3, "[] call life_fnc_adminHealSelf;", ""],
        ["STR_Admin_InfAmmo",    4, "[""ammo""] call life_fnc_adminSelfToggle;", "life_admin_infAmmo"],
        ["STR_Admin_Invisible",  4, "[] call life_fnc_adminInvisible;", "isObjectHidden player"],
        ["STR_Admin_Markers",    4, "[] spawn life_fnc_adminMarkers; closeDialog 0;", "life_markers"],
        ["STR_Admin_NoRecoil",   4, "[""recoil""] call life_fnc_adminSelfToggle;", "life_admin_noRecoil"],
        ["STR_Admin_NoStamina",  4, "[""stamina""] call life_fnc_adminSelfToggle;", "life_admin_noStamina"],
        ["STR_Admin_Teleport",   3, "[] call life_fnc_adminTeleport;", ""]
    ]],
    //Menus: open a centre panel, or a window of their own
    ["STR_Admin_Header_Menus", [
        ["STR_Admin_Logs",       5, "[""toggle""] call life_fnc_adminLogs;", "life_admin_logsMode"],
        ["STR_Admin_Arsenal",    5, "[] call life_fnc_adminArsenal;", ""],
        ["STR_Admin_Blacklist",  4, "[""toggle""] call life_fnc_adminBlacklist;", "life_admin_blacklistMode"],
        ["STR_Admin_Compensate", 2, "[""toggle""] call life_fnc_adminCompensate;", "life_admin_compMode"],
        ["STR_Admin_Debug",      5, "[] call life_fnc_adminDebugCon;", ""],
        ["STR_Admin_DebugCam",   4, "[] call life_fnc_adminDebugCam;", ""],
        ["STR_Admin_Esp",        4, "[""toggle""] call life_fnc_adminEsp;", "life_admin_espMode || {true in life_admin_esp}"],
        ["STR_Admin_Licenses",   4, "[""toggle""] call life_fnc_adminLicenses;", "life_admin_licenseMode"],
        ["STR_Admin_MoneyBank",  4, "[""toggle"",""bank""] call life_fnc_adminMoney;", "life_admin_moneyMode isEqualTo ""bank"""],
        ["STR_Admin_MoneyCash",  4, "[""toggle"",""cash""] call life_fnc_adminMoney;", "life_admin_moneyMode isEqualTo ""cash"""],
        ["STR_Admin_PItems",     4, "[""toggle""] call life_fnc_adminPlayerItems;", "life_admin_pitemsMode"],
        ["STR_Admin_SetCopLevel", 4, "[""toggle"",""cop""] call life_fnc_adminSetLevel;", "life_admin_levelMode isEqualTo ""cop"""],
        ["STR_Admin_SetMedLevel", 4, "[""toggle"",""med""] call life_fnc_adminSetLevel;", "life_admin_levelMode isEqualTo ""med"""],
        ["STR_Admin_VItems",     4, "[""toggle""] call life_fnc_adminVItems;", "life_admin_vitemsMode"],
        ["STR_Admin_Wanted",     3, "[] call life_fnc_adminWanted;", ""],
        ["STR_Admin_Environment",4, "[""toggle""] call life_fnc_adminEnvironment;", "life_admin_envMode"]
    ]]
];

private _selected = lbCurSel _cmdList;
life_admin_cmdMeta = []; //Per list row: [section (0 Commands, 1 Admin Powers, 2 Menus), name (STR_ key), "is on" condition], for logging (fn_adminExecute.sqf)
lbClear _cmdList;

{
    _x params ["_header","_commands"];
    private _sectionIndex = _forEachIndex;
    private _available = _commands select {(_x select 1) <= _level};

    //Only show a section header if the admin can use something in it
    if !(_available isEqualTo []) then {
        private _index = _cmdList lbAdd format ["- %1 -",localize _header];
        _cmdList lbSetData [_index,""];
        _cmdList lbSetColor [_index,[0.3843,0.7019,0.8862,1]];
        life_admin_cmdMeta set [_index,[-1,"",""]];

        {
            _x params ["_name","_minLevel","_code","_isOn"];
            private _key = _name;
            if (isLocalized _name) then {_name = localize _name;};
            private _index = _cmdList lbAdd format ["   %1",_name];
            _cmdList lbSetData [_index,_code];
            life_admin_cmdMeta set [_index,[_sectionIndex,_key,_isOn]];

            if (!(_isOn isEqualTo "") && {call compile _isOn}) then {
                _cmdList lbSetColor [_index,[0,1,0,1]]; //green = currently on
            };
        } forEach _available;
    };
} forEach _sections;

if (_selected > -1 && {_selected < lbSize _cmdList}) then {_cmdList lbSetCurSel _selected;};
