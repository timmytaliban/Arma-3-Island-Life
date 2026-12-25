/*
    File: fn_adminSetPanel.sqf

    Description:
    Shows one of the shared admin panels (dialog\admin_panels.hpp: same control ids,
    driven by these scripts) in the admin menu's centre column, or hides them all.
    The admin menu's own panels (Player Information, Licenses, Spawner, ...) are
    switched by fn_adminMenuPanel.sqf: showing one of these hides those ("admin"),
    and "info" goes back to its Player Information panel. The header is the centre
    title (3109).

    PARAMETERS:
        0: STRING - "info"     Back to the admin menu's Player Information (default)
                    "comp"     Comp: give money (fn_adminCompensate.sqf)
                    "env"      Weather / Time (fn_adminEnvironment.sqf)
                    "esp"      ESP (fn_adminEsp.sqf)
                    "logs"     Admin Logs (fn_adminLogs.sqf)
                    "kills"    Killfeed Logs (fn_adminKillLogs.sqf)
                    "policelogs" Police Logs (core/police/fn_policeLogs.sqf)
                    "esms"     Emergency Status (core/esms/fn_esmsPanel.sqf)
                    "jail"     Jail the selected player (fn_adminJail.sqf)
                    "msg"      Admin Message (fn_adminMessage.sqf)
                    "none"     Hide every shared panel, change nothing else (fn_adminMenuPanel.sqf)
*/
disableSerialization;
params [["_panel","info",[""]]];

private _display = [] call life_fnc_adminDisplay;
if (isNull _display) exitWith {};

//[panel, header text, controls]
private _panels = [
    ["comp",     "STR_Admin_Compensate", [2939,2940,2941,2942,2943,2944,3040,3041]],
    ["env",      "STR_Admin_Environment", [2945,2946,2947,2948,2949,2950,2951,2952,2953,2954,2955,2956,2957,2958,2967,2968,2969,2970,2971,2972,2973,2974]],
    ["esp",      "STR_Admin_Esp",         [2975,2976,2977,2978,2979,2980,2981,2982,2983,2984,2985,2986,2987,2988,2995]],
    ["logs",     "STR_Admin_Logs",        [2996,2998,2999,3000,3001,3002]],
    ["kills",    "STR_Admin_KillLogs",    [3015,3016,3017,3018,3020,3021]],
    ["policelogs","STR_Police_Cmd_Logs",  [3042,3043,3044,3045,3047,3048]],
    ["esms",     "STR_ESMS_Command",      [3022,3023,3024,3025,3026,3027,3028,3029,3030]],
    ["msg",      "STR_Admin_MsgCommand",  [3031,3032,3033,3034,3035,3036,3037,3038]],
    ["jail",     "STR_Admin_Jail",        [3005,3006,3007,3008,3009,3010,3011,3012,3013,3014]]
];
if ((_panels findIf {(_x select 0) isEqualTo _panel}) < 0 && {!(_panel isEqualTo "none")}) then {_panel = "info";};

//"info" / "none": every shared panel hidden
{
    _x params ["_name","","_ctrls"];
    private _show = _name isEqualTo _panel;
    {(_display displayCtrl _x) ctrlShow _show;} forEach _ctrls;
} forEach _panels;

life_admin_compMode = _panel isEqualTo "comp";
life_admin_envMode = _panel isEqualTo "env";
life_admin_espMode = _panel isEqualTo "esp";
life_admin_logsMode = _panel isEqualTo "logs";
life_admin_killLogsMode = _panel isEqualTo "kills";
life_admin_policeLogsMode = _panel isEqualTo "policelogs";
life_admin_esmsMode = _panel isEqualTo "esms";
if (!life_admin_esmsMode && {!life_police_esmsMode}) then {life_esms_panelOpen = false;};
life_admin_jailMode = _panel isEqualTo "jail";
life_admin_msgMode = _panel isEqualTo "msg";

if (_panel isEqualTo "none") exitWith {};
if (_panel isEqualTo "info") exitWith {["info"] call life_fnc_adminMenuPanel;};

//The admin menu's own panels hidden, then the header
["admin"] call life_fnc_adminMenuPanel;
(_display displayCtrl 3109) ctrlSetText localize ((_panels select (_panels findIf {(_x select 0) isEqualTo _panel})) select 1);
