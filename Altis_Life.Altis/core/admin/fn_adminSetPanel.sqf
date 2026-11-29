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
*/
disableSerialization;
params [["_panel","info",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};

//[panel, header text, controls]
private _panels = [
    ["info",     "STR_Admin_PlayerInfo", [2903]],
    ["vitems",   "STR_Admin_VItems",     [2913,2914,2915,2916,2918]],
    ["licenses", "STR_Admin_Licenses",   [2919,2920,2921,2922]]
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

[] call life_fnc_adminCommandList;
