#include "..\..\script_macros.hpp"
/*
    File: fn_adminInfo.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    A player's live info, sent by their own game (TON_fnc_player_query) when they're
    selected in the admin menu. The live Steam name and virtual items are kept
    (life_sa_live) and the Player Information panel is redrawn (fn_adminPlayerInfo.sqf).

    PARAMETERS:
        [bank, cash, owner, unit, Steam name, UID, side, carry weight, max weight, virtual items [[class, amount], ...]]
*/
disableSerialization;
_this params [["_bank",0],["_cash",0],"",["_unit",objNull],["_steamName",""],["_uid",""],["_side",""],["_carry",0,[0]],["_maxWeight",0,[0]],["_vItems",[],[[]]]];
if !(_steamName isEqualType "") then {_steamName = "Not a Steam User!";};

if (isNull (findDisplay 3100)) exitWith {};
if !(_uid isEqualTo life_sa_selected) exitWith {}; //Another player was selected meanwhile
life_sa_live = [_uid,_steamName,_carry,_maxWeight,_vItems];
if (life_sa_panel isEqualTo "info") then {["render"] call life_fnc_adminPlayerInfo;};
