#include "..\..\script_macros.hpp"
/*
    File: fn_adminHealReceive.sqf

    Description:
    Fully heals THIS player: damage, hunger and thirst, ends any drug / item
    buffs and debuffs (life_fnc_buffRemove), and removes being
    tazed or restrained. Used by the admin menu:
        - Heal (Self)   calls it directly.
        - Heal Player   goes through the server (TON_fnc_adminHeal, which
                        checks the admin's level) and runs it on the target.
    When remote executed, it's only accepted from the server.

    PARAMETERS:
        0: STRING - Admin's name ("" when healing yourself)
*/
params [["_adminName","",[""]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!alive player) exitWith {};

//Health, hunger, thirst
player setDamage 0;
life_hunger = 100;
life_thirst = 100;

//Drug / item buffs and debuffs end (Config_Buffs.hpp: stamina, sway, thirst / hunger speed, HUD icons),
//and any other thirst / hunger speed changes (life_fnc_survivalModifier)
[] call life_fnc_buffRemove;
life_survival_mods = [];

//Tazed (fn_tazed.sqf): attached to a ground object with input disabled
if (life_istazed) then {
    life_istazed = false;
    disableUserInput false;
    if !(player getVariable ["Escorting",false]) then {detach player;};
    if !(life_god) then {player allowDamage true;};
    [player,"AmovPpneMstpSrasWrflDnon"] remoteExecCall ["life_fnc_animSync",RCLIENT];
};

//Restrained (fn_restrain.sqf ends its loop once "restrained" is false)
if (player getVariable ["restrained",false]) then {
    player setVariable ["restrained",false,true];
    player setVariable ["Escorting",false,true];
    player setVariable ["transporting",false,true];
    detach player;
};

[] call life_fnc_hudUpdate;

if (_adminName isEqualTo "") then {
    hint localize "STR_ANOTF_HealedSelf";
} else {
    hint format [localize "STR_NOTF_AdminHealedBy",_adminName];
};
