#include "..\..\script_macros.hpp"
/*
    File: fn_adminHealReceive.sqf

    Description:
    Fully heals THIS player (and revives them if they're dead waiting for a revive):
    damage, hunger and thirst, ends any drug / item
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

//Dead and waiting for a revive (death screen up, body on the ground): revived first, like a medic's
//revive (fn_revived.sqf) but free: gear back, where they died, death screen closed
private _revived = false;
private _corpse = missionNamespace getVariable ["life_corpse",objNull];
if (!isNull (findDisplay 7300) && {!isNull _corpse}) then {
    [life_save_gear] spawn life_fnc_loadDeadGear;
    (findDisplay 7300) closeDisplay 2; //The death screen itself: closeDialog 0 would close the admin menu instead if it's open on top
    life_deathCamera cameraEffect ["TERMINATE","BACK"];
    camDestroy life_deathCamera;

    player setDir (getDir _corpse);
    player setPosASL (visiblePositionASL _corpse);
    _corpse setVariable ["realname",nil,true];
    _corpse setVariable ["Revive",nil,true];
    _corpse setVariable ["name",nil,true];
    [_corpse] remoteExecCall ["life_fnc_corpse",RANY];
    deleteVehicle _corpse;

    life_action_inUse = false;
    life_drop_inUse = false;
    life_is_alive = true;
    player setVariable ["Revive",nil,true];
    player setVariable ["name",nil,true];
    player setVariable ["Reviving",nil,true];
    [] call life_fnc_playerSkins;
    _revived = true;
};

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
    player setVariable ["ziptied",false,true];
    player setVariable ["restrainedDown",false,true];
    detach player;
};

[] call life_fnc_hudUpdate;
if (_revived) then {[] call SOCK_fnc_updateRequest;}; //Saved alive again (as after a medic's revive)

if (_adminName isEqualTo "") then {
    hint localize "STR_ANOTF_HealedSelf";
} else {
    hint format [localize (["STR_NOTF_AdminHealedBy","STR_NOTF_AdminRevivedBy"] select _revived),_adminName];
};
