#include "..\..\script_macros.hpp"
/*
    File: fn_esmsHud.sqf

    Description:
    Draws the Emergency Status at the bottom right of the HUD (hud_stats.hpp,
    2220): "Emergency Status: Normal", the state in its colour (Config_ESMS.hpp).
    The state comes from the server (life_esms, TON_fnc_esmsSet); this runs
    when it changes and whenever the HUD is updated (fn_hudUpdate.sqf).
    Hover it with the player menu (Y) open for the details (fn_buffTooltips.sqf).
*/
disableSerialization;
private _ctrl = LIFEctrl(2220);
if (isNull _ctrl) exitWith {};

([] call life_fnc_esmsState) params ["","_name","_hex"];
_ctrl ctrlSetStructuredText parseText format ["<t align='center' size='0.85'>%1 <t color='%2' font='RobotoCondensedBold'>%3</t></t>",
    localize "STR_ESMS_Title",_hex,_name];
