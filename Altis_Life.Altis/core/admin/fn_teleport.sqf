/*
    File: fn_teleport.sqf
    Author: ColinM9991
    Credits: To original script author(s)
    Description:
    Teleport to chosen position.
*/
private ["_pos"];
life_admin_tpPending = false; //Tells fn_adminTeleport.sqf the teleport happened (not cancelled)
_pos = [_this select 0, _this select 1, _this select 2];
(vehicle player) setPos [_pos select 0, _pos select 1, 0];
onMapSingleClick "";
openMap [false, false];
hint localize "STR_NOTF_Teleport";
["STR_Admin_Teleport",objNull,format ["To grid %1",mapGridPosition _pos]] call life_fnc_adminLog;
