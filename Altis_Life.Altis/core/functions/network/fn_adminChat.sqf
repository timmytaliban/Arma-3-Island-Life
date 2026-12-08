/*
    File: fn_adminChat.sqf

    Description:
    Shows a message in the red "ADMIN" chat channel (created by the server in life_server\init.sqf
    and joined by every player through TON_fnc_manageSC). Falls back to systemChat if the
    channel isn't available yet (e.g. very early in the client's init).
    Use [4,...] with life_fnc_broadcast to send it over the network.

    Parameter(s):
    0: STRING - message
*/
params [["_msg","",[""]]];
if (_msg isEqualTo "" || {!hasInterface}) exitWith {};

private _channel = missionNamespace getVariable ["life_radio_admin",-1];
if (_channel < 1 || {isNull player}) exitWith {systemChat _msg;};

player customChat [_channel,_msg];
