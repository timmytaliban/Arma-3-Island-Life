/*
    File: fn_adminSetPanel.sqf

    Description:
    Switches what the admin menu's centre column shows, and refreshes the
    command list so the Virtual Items / License Menu toggles show green
    while their panel is open.

    PARAMETERS:
        0: STRING - "info"     Selected player's info (default)
                    "vitems"   Virtual Items list (fn_adminVItems.sqf)
                    "licenses" Selected player's licenses (fn_adminLicenses.sqf)
                    "blacklist" Selected player's BLUFOR blacklist status (fn_adminBlacklist.sqf)
                    "level"    Selected player's cop / medic level (fn_adminSetLevel.sqf)
*/
disableSerialization;
params [["_panel","info",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};

//[panel, header text, controls]
private _panels = [
    ["info",     "STR_Admin_PlayerInfo", [2903,2927,2928,2929,2930,2931,2932,2933,2934]],
    ["vitems",   "STR_Admin_VItems",     [2913,2914,2915,2916,2918]],
    ["licenses", "STR_Admin_Licenses",   [2919,2920,2921,2922]],
    ["blacklist","STR_Admin_Blacklist",  [2923,2924,2925,2926]],
    ["level",    "STR_Admin_LevelHeader", [2935,2936,2937,2938]]
];
if ((_panels findIf {(_x select 0) isEqualTo _panel}) < 0) then {_panel = "info";};

{
    _x params ["_name","_header","_ctrls"];
    private _show = _name isEqualTo _panel;
    {(_display displayCtrl _x) ctrlShow _show;} forEach _ctrls;
    if (_show) then {(_display displayCtrl 2917) ctrlSetText localize _header;};
} forEach _panels;

life_admin_vitemsMode = _panel isEqualTo "vitems";
life_admin_licenseMode = _panel isEqualTo "licenses";
life_admin_blacklistMode = _panel isEqualTo "blacklist";
if !(_panel isEqualTo "level") then {life_admin_levelMode = "";}; //Set to "cop" / "med" by fn_adminSetLevel.sqf before opening

[] call life_fnc_adminCommandList;
