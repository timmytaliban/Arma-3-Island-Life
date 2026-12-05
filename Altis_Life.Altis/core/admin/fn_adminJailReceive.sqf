#include "..\..\script_macros.hpp"
/*
    File: fn_adminJailReceive.sqf

    Description:
    Runs on a player an admin jailed (admin menu Jail; sent by
    TON_fnc_adminJail on the server, so it's only accepted from the server).
    Released from restraints / escorts, put in the jail (jail_marker) and held
    there for the minutes given: leaving (or dying and respawning) puts them
    straight back. A countdown
    and the reason show on screen. When the time's up they're released at
    jail_release. Nothing is taken from them and their wanted record is
    unchanged (unlike a police arrest, fn_jail.sqf).
    If they're already in jail this replaces their sentence with this one.
    Leaving doesn't end it: the server remembers it and puts them back for the
    time that's left when they next spawn (TON_fnc_adminJailCheck, admin_jail table; restarts too).

    PARAMETERS:
        0: NUMBER - Minutes
        1: STRING - Reason
        2: STRING - Admin's name
        3: NUMBER - (Optional) Seconds left (rejoining), instead of the minutes
*/
params [["_minutes",0,[0]],["_reason","",[""]],["_adminName","",[""]],["_seconds",-1,[0]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_minutes < 1 || {!alive player}) exitWith {};

//A newer admin jail replaces this one (the old loop sees the id change and stops)
life_admin_jailId = (missionNamespace getVariable ["life_admin_jailId",0]) + 1;
private _id = life_admin_jailId;

//Out of restraints / escorts / vehicles, into the jail
player setVariable ["restrained",false,true];
player setVariable ["Escorting",false,true];
player setVariable ["transporting",false,true];
player setVariable ["ziptied",false,true];
player setVariable ["restrainedDown",false,true];
//Escorting someone: let go of them (they stay restrained)
private _escorted = player getVariable ["escortingPlayer",objNull];
if (!isNull _escorted) then {
    detach _escorted;
    _escorted setVariable ["Escorting",false,true];
};
player setVariable ["escortingPlayer",nil];
player setVariable ["isEscorting",false];
detach player;
if !(isNull objectParent player) then {moveOut player;};
player setPos (getMarkerPos "jail_marker");
life_is_arrested = true;
life_admin_jailed = true; //Not saved as a police arrest (fn_updateRequest.sqf / fn_updatePartial.sqf): the admin_jail table has it

titleText [format [localize "STR_NOTF_AdminJailed",_adminName,_minutes],"PLAIN"];
private _end = time + ([_minutes * 60,_seconds] select (_seconds > 0)); //Rejoined: what was left
private _safeReason = toString ((toArray _reason) - [60,62,38]);

[_id,_end,_safeReason] spawn {
    params ["_id","_end","_reason"];
    private _escDist = [[["Altis", 60], ["Tanoa", 145]]] call TON_fnc_terrainSort;

    for "_i" from 0 to 1 step 0 do {
        if !(life_admin_jailId isEqualTo _id) exitWith {}; //Replaced by a newer admin jail
        //Died: not "arrested" while dead (the police jail would take over on respawn), back in jail once respawned
        if (!alive player) then {
            life_is_arrested = false;
            waitUntil {uiSleep 1; alive player && {!isNull player}};
            uiSleep 3; //Let the respawn finish
            if (life_admin_jailId isEqualTo _id && {time < _end}) then {
                life_is_arrested = true;
                player setPos (getMarkerPos "jail_marker");
            };
        };
        if !(life_admin_jailId isEqualTo _id) exitWith {};
        if (time >= _end) exitWith {
            life_is_arrested = false;
            life_admin_jailed = false;
            player forceWalk false;
            player setPos (getMarkerPos "jail_release");
            hint localize "STR_NOTF_AdminJailReleased";
        };

        //No leaving
        if (player distance (getMarkerPos "jail_marker") > _escDist) then {player setPos (getMarkerPos "jail_marker");};
        if (LIFE_SETTINGS(getNumber,"jail_forceWalk") isEqualTo 1) then {player forceWalk true;};

        hintSilent parseText format ["<t size='1.2' color='#FF4D4D'>%1</t><br/><t size='2'>%2</t><br/><br/><t color='#B5B5B5'>%3</t><br/>%4",
            localize "STR_NOTF_AdminJailTitle",[(_end - time) max 0,"MM:SS"] call BIS_fnc_secondsToString,localize "STR_Admin_JailReason",_reason];
        uiSleep 1;
    };
};
