/*
    File: fn_hudMessage.sqf

    Description:
    Shows a short coloured message just above the HUD (where the healing /
    item progress bar goes, dialog\progress.hpp life_progress_heal), for a
    few seconds. Skipped while a progress bar is running there.

    PARAMETERS:
        0: STRING - Message
        1: ARRAY  - (Optional) Colour RGBA, default white
        2: NUMBER - (Optional) Seconds, default 3

    EXAMPLE:
        ["Healing interrupted",[1,0.25,0.25,1]] call life_fnc_hudMessage;
*/
disableSerialization;
params [["_msg","",[""]],["_colour",[1,1,1,1],[[]]],["_seconds",3,[0]]];

if (missionNamespace getVariable ["life_hudBarActive",false]) exitWith {};

"progressBarHeal" cutRsc ["life_progress_heal","PLAIN"];
private _ui = uiNamespace getVariable ["life_progress_heal",displayNull];
if (isNull _ui) exitWith {};
(_ui displayCtrl 38211) ctrlShow false; //Bar
(_ui displayCtrl 38213) ctrlShow false; //Background
private _text = _ui displayCtrl 38212;
_text ctrlSetTextColor _colour;
_text ctrlSetText _msg;

[_ui,_seconds] spawn {
    params ["_ui","_seconds"];
    uiSleep _seconds;
    //Only clear it if nothing newer replaced it
    if ((uiNamespace getVariable ["life_progress_heal",displayNull]) isEqualTo _ui && {!(missionNamespace getVariable ["life_hudBarActive",false])}) then {
        "progressBarHeal" cutText ["","PLAIN"];
    };
};
