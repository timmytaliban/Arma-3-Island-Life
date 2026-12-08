/*
    File: fn_adminSetPanel.sqf

    Description:
    Switches what the admin menu's centre column shows, and refreshes the
    command list so a panel's command shows green while it's open.

    Also used by the Super Admin Menu, which has copies of some of these
    panels (same control ids: ESP, Comp, Weather / Time, Admin Logs, Jail):
    there, "info" goes back to its own Player Information panel
    (fn_saSetPanel.sqf), and any other panel hides the Super Admin Menu's
    own panels first. The header is that menu's centre title (3109).

    PARAMETERS:
        0: STRING - "info"     Selected player's info (default)
                    "vitems"   Virtual Items list (fn_adminVItems.sqf)
                    "licenses" Selected player's licenses (fn_adminLicenses.sqf)
                    "blacklist" Selected player's BLUFOR blacklist status (fn_adminBlacklist.sqf)
                    "level"    Selected player's cop / medic level (fn_adminSetLevel.sqf)
                    "comp"     Comp: give money (fn_adminCompensate.sqf)
                    "env"      Weather / Time (fn_adminEnvironment.sqf)
                    "pitems"   Selected player's virtual items (fn_adminPlayerItems.sqf)
                    "esp"      ESP (fn_adminEsp.sqf)
                    "money"    Modify Cash / Bank Money (fn_adminMoney.sqf)
                    "logs"     Admin Logs (fn_adminLogs.sqf)
                    "kills"    Killfeed Logs (fn_adminKillLogs.sqf)
                    "esms"     Emergency State (core/esms/fn_esmsPanel.sqf)
                    "jail"     Jail the selected player (fn_adminJail.sqf)
                    "msg"      Admin Message (fn_adminMessage.sqf)
                    "none"     (Super Admin Menu) hide every admin panel, change nothing else
*/
disableSerialization;
params [["_panel","info",[""]]];

private _sa = !isNull (findDisplay 3100);
private _display = [] call life_fnc_adminDisplay;
if (isNull _display) exitWith {};

//[panel, header text, controls]
private _panels = [
    ["info",     "STR_Admin_PlayerInfo", [2959,2960,2927,2928,2929,2930,2931,2932,2933,2934]],
    ["vitems",   "STR_Admin_VItems",     [2913,2914,2915,2916,2918,3039]],
    ["licenses", "STR_Admin_Licenses",   [2919,2920,2921,2922]],
    ["blacklist","STR_Admin_Blacklist",  [2923,2924,2925,2926]],
    ["level",    "STR_Admin_LevelHeader", [2935,2936,2937,2938]],
    ["comp",     "STR_Admin_Compensate", [2939,2940,2941,2942,2943,2944]],
    ["env",      "STR_Admin_Environment", [2945,2946,2947,2948,2949,2950,2951,2952,2953,2954,2955,2956,2957,2958,2967,2968,2969,2970,2971,2972,2973,2974]],
    ["pitems",   "STR_Admin_PItems",      [2961,2962,2963,2964,2965,2966]],
    ["esp",      "STR_Admin_Esp",         [2975,2976,2977,2978,2979,2980,2981,2982,2983,2984,2985,2986,2987,2988,2995]],
    ["money",    "STR_Admin_MoneyCash",   [2989,2990,2991,2992]],
    ["logs",     "STR_Admin_Logs",        [2996,2998,2999,3000,3001,3002]],
    ["kills",    "STR_Admin_KillLogs",    [3015,3016,3017,3018,3020,3021]],
    ["esms",     "STR_ESMS_Command",      [3022,3023,3024,3025,3026,3027,3028,3029,3030]],
    ["msg",      "STR_Admin_MsgCommand",  [3031,3032,3033,3034,3035,3036,3037,3038]],
    ["jail",     "STR_Admin_Jail",        [3005,3006,3007,3008,3009,3010,3011,3012,3013,3014]]
];
private _known = (_panels findIf {(_x select 0) isEqualTo _panel}) > -1;
if (!_known && {!(_panel isEqualTo "none")}) then {_panel = "info";};
//Super Admin Menu: "info" is its own panel, so every admin panel is hidden
private _showPanel = if (_sa && {_panel isEqualTo "info"}) then {"none"} else {_panel};

{
    _x params ["_name","_header","_ctrls"];
    private _show = _name isEqualTo _showPanel;
    {(_display displayCtrl _x) ctrlShow _show;} forEach _ctrls; //(Controls a menu doesn't have are skipped)
} forEach _panels;

life_admin_vitemsMode = _panel isEqualTo "vitems";
life_admin_licenseMode = _panel isEqualTo "licenses";
life_admin_blacklistMode = _panel isEqualTo "blacklist";
if !(_panel isEqualTo "level") then {life_admin_levelMode = "";}; //Set to "cop" / "med" by fn_adminSetLevel.sqf before opening
life_admin_compMode = _panel isEqualTo "comp";
life_admin_envMode = _panel isEqualTo "env";
life_admin_pitemsMode = _panel isEqualTo "pitems";
life_admin_espMode = _panel isEqualTo "esp";
life_admin_logsMode = _panel isEqualTo "logs";
life_admin_killLogsMode = _panel isEqualTo "kills";
life_admin_esmsMode = _panel isEqualTo "esms";
if (!life_admin_esmsMode && {!life_police_esmsMode}) then {life_esms_panelOpen = false;};
life_admin_jailMode = _panel isEqualTo "jail";
life_admin_msgMode = _panel isEqualTo "msg";
if !(_panel isEqualTo "money") then {life_admin_moneyMode = "";}; //Set to "cash" / "bank" by fn_adminMoney.sqf before opening

if (_panel isEqualTo "none") exitWith {};
private _header = (_panels select (_panels findIf {(_x select 0) isEqualTo _panel})) select 1;

if (_sa) then {
    //Super Admin Menu: its own panels hidden (or back to its Player Information), then the header
    if (_panel isEqualTo "info") exitWith {["info"] call life_fnc_saSetPanel;};
    ["admin"] call life_fnc_saSetPanel;
    (_display displayCtrl 3109) ctrlSetText localize _header;
} else {
    (_display displayCtrl 2917) ctrlSetText localize _header;
    [] call life_fnc_adminCommandList;
};
