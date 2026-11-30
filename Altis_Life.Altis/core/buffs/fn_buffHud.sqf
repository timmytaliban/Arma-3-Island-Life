#include "..\..\script_macros.hpp"
/*
    File: fn_buffHud.sqf

    Description:
    Draws one icon per active buff to the right of the HUD (dialog\hud_stats.hpp),
    up to 3, in the order they were taken. The icon is the buff's "icon" from
    Config_Buffs.hpp, or the map's Medicine marker (loc_heal) if it has none,
    tinted with its iconColour. Blinks in the last 30 seconds.
*/
#define BUFF_ICONS [2210,2211,2212]
#define BUFF_BACKS [2215,2216,2217]
#define BLINK_SECONDS 30
disableSerialization;

if (isNull LIFEdisplay) exitWith {};
private _default = getText (configFile >> "CfgMarkers" >> "loc_heal" >> "icon");
private _blinkOff = ((floor (diag_tickTime * 2)) mod 2) isEqualTo 1;

{
    private _icon = LIFEctrl(_x);
    private _back = LIFEctrl((BUFF_BACKS select _forEachIndex));
    private _entry = life_buffs param [_forEachIndex,[]];

    if (_entry isEqualTo []) then {
        _icon ctrlSetText "";
        _back ctrlSetBackgroundColor [0,0,0,0];
    } else {
        private _cfg = missionConfigFile >> "Buffs" >> (_entry select 0);
        private _path = getText (_cfg >> "icon");
        if (_path isEqualTo "") then {_path = _default;};
        private _colour = getArray (_cfg >> "iconColour");
        if !(count _colour isEqualTo 4) then {_colour = [1,1,1,1];};
        if (_blinkOff && {((_entry select 1) - time) < BLINK_SECONDS}) then {_colour = [_colour select 0,_colour select 1,_colour select 2,0.25];};

        _icon ctrlSetText _path;
        _icon ctrlSetTextColor _colour;
        _back ctrlSetBackgroundColor [0,0,0,0.35];
    };
} forEach BUFF_ICONS;
