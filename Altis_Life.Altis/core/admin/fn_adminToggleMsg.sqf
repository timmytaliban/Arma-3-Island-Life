/*
    File: fn_adminToggleMsg.sqf

    Description:
    Tells the admin an on / off command changed (God Mode, Invisible, Markers,
    Fly Mode, Infinite Ammo, No Recoil, No Stamina): "God Mode: ON" in green
    (or "OFF" in red) above the HUD (life_fnc_hudMessage), and as a hint.
    Called by those commands, so it works from both admin menus.

    PARAMETERS:
        0: STRING - The command's name (STR_ key)
        1: BOOL   - On now
        2: STRING - (Optional) Extra line for the hint (e.g. Fly Mode's controls)
*/
params [["_nameKey","",[""]],["_on",false,[false]],["_extra","",[""]]];

private _text = format ["%1: %2",localize _nameKey,localize (["STR_Admin_ToggleOff","STR_Admin_ToggleOn"] select _on)];
[_text,[[1,0.3,0.3,1],[0.3,1,0.35,1]] select _on,3] call life_fnc_hudMessage;
hint ([_text,_text + "\n\n" + _extra] select !(_extra isEqualTo ""));
