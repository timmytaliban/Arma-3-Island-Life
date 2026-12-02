#include "\life_server\script_macros.hpp"
/*
    File: fn_killFeed.sqf

    Description:
    A player was killed by another player (sent by the victim's game,
    fn_onPlayerKilled.sqf). Only accepted from the victim's own game.
      - Everyone's chat: "Victim (Side) was killed by Attacker (Side)"
        (civilians in a gang: "Name (Civilian - Gang)")
      - The attacker: "You killed: Victim" above their HUD (life_fnc_killFeedKiller)
      - Kept for the admin menus' Killfeed Logs (TON_fnc_killLogRequest, the last
        500 since the server started) and written to the RPT as [KILL LOG]:
        time, both players (with Steam IDs), weapon / vehicle, distance, where.

    PARAMETERS:
        0: OBJECT - The victim
        1: OBJECT - The attacker (the player who did it, e.g. the driver for a roadkill)
*/
#define LOG_KEEP 500

params [["_victim",objNull,[objNull]],["_attacker",objNull,[objNull]]];

if (isNull _victim || {isNull _attacker} || {_victim isEqualTo _attacker} || {!isPlayer _attacker}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _victim))}) exitWith {}; //Only the victim's own game reports its death

//"Name (Side)" or "Name (Civilian - Gang)"
private _fnc_label = {
    params ["_unit"];
    private _name = _unit getVariable ["realname",name _unit];
    private _side = switch (side (group _unit)) do {
        case west: {localize "STR_Admin_LicenseSideCop"};
        case independent: {localize "STR_Admin_LicenseSideMed"};
        default {localize "STR_Admin_LicenseSideCiv"};
    };
    private _gang = (group _unit) getVariable ["gang_name",""];
    if (side (group _unit) isEqualTo civilian && {_gang isEqualType ""} && {!(_gang isEqualTo "")}) then {
        format ["%1 (%2 - %3)",_name,_side,_gang]
    } else {
        format ["%1 (%2)",_name,_side]
    };
};

private _victimLabel = [_victim] call _fnc_label;
private _attackerLabel = [_attacker] call _fnc_label;

//Weapon: what the attacker had out, or the vehicle (its weapon if it has one) if they were in one
private _veh = objectParent _attacker;
private _weapon = if (isNull _veh) then {
    private _w = currentWeapon _attacker;
    if (_w isEqualTo "") then {"-"} else {getText (configFile >> "CfgWeapons" >> _w >> "displayName")}
} else {
    private _vName = getText (configFile >> "CfgVehicles" >> typeOf _veh >> "displayName");
    private _vw = currentWeapon _veh;
    if (_vw isEqualTo "" || {_attacker isEqualTo driver _veh}) then {_vName} else {format ["%1 (%2)",getText (configFile >> "CfgWeapons" >> _vw >> "displayName"),_vName]}
};
if (_weapon isEqualTo "") then {_weapon = "-";};
private _distance = round (_victim distance _attacker);

//Chat for everyone, and the attacker's HUD message
[0,"STR_KillFeed_Chat",true,[_victimLabel,_attackerLabel]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
[_victim getVariable ["realname",name _victim]] remoteExecCall ["life_fnc_killFeedKiller",owner _attacker];

//Logs: RPT + memory for the Killfeed Logs panel. Real time = when the mission started + time since
(missionStart + [0,0,0,0,0,0]) params ["","","","_h","_m","_s"];
private _secs = round ((_h * 3600) + (_m * 60) + _s + time) mod 86400;
private _fnc_two = {params ["_n"]; [str _n,"0" + str _n] select (_n < 10)};
private _clock = format ["%1:%2:%3",[floor (_secs / 3600)] call _fnc_two,[floor ((_secs mod 3600) / 60)] call _fnc_two,[_secs mod 60] call _fnc_two];

private _entry = [_clock,
    _victimLabel,getPlayerUID _victim,mapGridPosition _victim,
    _attackerLabel,getPlayerUID _attacker,mapGridPosition _attacker,
    _weapon,_distance];
diag_log format ["[KILL LOG] %1 (%2) at %3 was killed by %4 (%5) at %6 | Weapon: %7 | Distance: %8m",
    _victimLabel,getPlayerUID _victim,mapGridPosition _victim,_attackerLabel,getPlayerUID _attacker,mapGridPosition _attacker,_weapon,_distance];
if (isNil "life_kill_logs") then {life_kill_logs = [];};
life_kill_logs pushBack _entry;
if (count life_kill_logs > LOG_KEEP) then {life_kill_logs deleteAt 0;};
