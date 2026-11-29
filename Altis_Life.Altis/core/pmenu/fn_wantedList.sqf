/*
    Copyright Â© 2013 Bryan "Tonic" Boardwine, All rights reserved
    See http://armafiles.info/life/list.txt for servers that are permitted to use this code.
    File: fn_wantedList.sqf
    Author: Bryan "Tonic" Boardwine"

    Description:
    Receives the online wanted players from the server ([[uid, name], ...]),
    stores them, and redraws the Wanted menu's player list (fn_wantedSwitch.sqf).
*/
disableSerialization;
params [["_info",[],[[]]]];

if (isNull (findDisplay 2400)) exitWith {};

life_wanted_cache = _info apply {[_x select 0, _x select 1]};
ctrlSetText [2404,"Connection Established"];

[life_wanted_mode] call life_fnc_wantedSwitch;
