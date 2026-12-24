#include "..\..\script_macros.hpp"
/*
    File: fn_adminMenuPanel.sqf

    Description:
    Switches what the Super Admin Menu's centre column shows, and handles
    the side dropdown in its title bar (life_sa_side: "civ", "cop", "med").
    Every centre panel shows / changes the side picked there.

    PARAMETERS:
        0: STRING - "info"      Player Information (default)
                    "licenses"  License Menu (fn_adminLicenses.sqf)
                    "items"     Manage Virtual Items (fn_adminPlayerItems.sqf)
                    "spawner"   Virtual Item Spawner (fn_adminSpawner.sqf)
                    "vehicles"  Manage Vehicles (fn_adminVehicles.sqf)
                    "houses"    Manage Houses (fn_adminHouses.sqf)
                    "gangs"     Manage Gangs (fn_adminGangs.sqf)
                    "edit"      Set Cop / Indep Level, Set Bank / Cash Money, Blacklist (fn_adminEdit.sqf)
                    "admin"     Hide these panels: an admin menu panel is showing (fn_adminSetPanel.sqf)
                    "side"      The side dropdown changed: refresh the open panel
                    "sides"     Fill the side dropdown (menu opened)
*/
disableSerialization;
params [["_panel","info",[""]]];

private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _combo = _display displayCtrl 3110;

//Circle next to the dropdown: blue BLUFOR, green INDEP, purple Civilian
private _fnc_dot = {
    (_display displayCtrl 3116) ctrlSetTextColor (switch (life_sa_side) do {
        case "cop": {[0.2,0.5,1,1]};
        case "med": {[0.2,0.85,0.3,1]};
        default {[0.7,0.3,0.9,1]};
    });
};

if (_panel isEqualTo "sides") exitWith {
    call _fnc_dot;
    lbClear _combo;
    {
        _x params ["_key","_flag"];
        private _index = _combo lbAdd localize _key;
        _combo lbSetData [_index,_flag];
        if (_flag isEqualTo life_sa_side) then {_combo lbSetCurSel _index;}; //"side" ignores it (already that side)
    } forEach [["STR_Admin_LicenseSideCop","cop"],["STR_Admin_LicenseSideMed","med"],["STR_Admin_LicenseSideCiv","civ"]]; //BLUFOR, INDEP, Civilian
};

if (_panel isEqualTo "side") exitWith {
    private _flag = _combo lbData (lbCurSel _combo);
    if (_flag isEqualTo "" || {_flag isEqualTo life_sa_side}) exitWith {};
    life_sa_side = _flag;
    call _fnc_dot;
    [] call life_fnc_adminStatus;
    switch (life_sa_panel) do {
        case "info":     {["render"] call life_fnc_adminPlayerInfo;};
        case "licenses": {["refresh"] call life_fnc_adminLicenses;};
        case "items":    {["refresh"] call life_fnc_adminPlayerItems;};
        case "vehicles": {["refresh"] call life_fnc_adminVehicles;};
    };
};

//[panel, header text, controls]
private _panels = [
    ["info",     "STR_Admin_PlayerInfo", [3104,3111,3112,3113,3114,3117,3118]],
    ["licenses", "STR_Admin_Licenses",   [3120,3121,3122,3123]],
    ["items",    "STR_SA_ManageItems",   [3130,3131,3132,3133,3134,3135]],
    ["spawner",  "STR_SA_Spawner",       [3140,3141,3142,3143,3144,3145]],
    ["vehicles", "STR_SA_ManageVehicles", [3160,3161,3162,3163,3164,3165]],
    ["houses",   "STR_SA_ManageHouses",   [3180,3181,3182,3183,3184,3185,3186,3187,3188,3189]], //Which of these show: fn_adminHouses.sqf
    ["gangs",    "STR_SA_ManageGangs",    [3190,3191,3192,3193,3194]],
    ["edit",     "STR_SA_Blacklist",     [3150,3151,3152,3153,3154,3155,3156,3157,3158]] //Header + which of these show: fn_adminEdit.sqf
];
//"admin": an admin menu panel (ESP, Comp, Weather / Time, Admin Logs, Jail) is showing instead (fn_adminSetPanel.sqf)
if ((_panels findIf {(_x select 0) isEqualTo _panel}) < 0 && {!(_panel isEqualTo "admin")}) then {_panel = "info";};
//One of these panels: hide the admin menu panels
if !(_panel isEqualTo "admin") then {["none"] call life_fnc_adminSetPanel;};

{
    _x params ["_name","_header","_ctrls"];
    private _show = _name isEqualTo _panel;
    {(_display displayCtrl _x) ctrlShow _show;} forEach _ctrls;
    if (_show) then {(_display displayCtrl 3109) ctrlSetText localize _header;};
} forEach _panels;

life_sa_panel = _panel;
(_display displayCtrl 3170) ctrlShow (_panel in ["licenses","items","vehicles","spawner"]); //Status line: LIVE / OFFLINE + side
[] call life_fnc_adminStatus;
[] call life_fnc_adminCommandList; //Open panel's command shows green
