#include "..\..\script_macros.hpp"
/*
    File: fn_adminDebugCam.sqf

    Description:
    Opens Arma's built-in free camera (the "Splendid Camera", BIS_fnc_camera)
    for the admin: fly the camera anywhere to look around or take screenshots.
    Only you see it, and your character stays where it is.
    Close it with the camera's own exit (Escape / Backspace).
*/
#define MIN_ADMIN_LEVEL 4

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

closeDialog 0;
[] spawn BIS_fnc_camera;
