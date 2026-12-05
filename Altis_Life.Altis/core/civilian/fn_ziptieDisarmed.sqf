#include "..\..\script_macros.hpp"
/*
    File: fn_ziptieDisarmed.sqf

    Description:
    Runs on a restrained player who's being disarmed (civilian interaction menu,
    fn_ziptieAction.sqf "disarm"). Removes their primary weapon, handgun and
    launcher (with their attachments), and every radio and GPS (worn or carried).

    PARAMETERS:
        0: OBJECT - Who's disarming them
*/
params [["_by",objNull,[objNull]]];

if (isNull _by || {!alive player}) exitWith {};
if !(player getVariable ["restrained",false]) exitWith {}; //Only while restrained
if (_by distance player > 6) exitWith {};

{
    if !(_x isEqualTo "") then {player removeWeapon _x;};
} forEach [primaryWeapon player, handgunWeapon player, secondaryWeapon player];

//Radios and GPS: by their item type, so modded ones go too
private _fnc_isRadioGps = {
    params ["_item"];
    (getText (configFile >> "CfgWeapons" >> _item >> "simulation")) in ["ItemRadio","ItemGPS"]
};
{
    if ([_x] call _fnc_isRadioGps) then {player unlinkItem _x;};
} forEach (assignedItems player);
{
    if ([_x] call _fnc_isRadioGps) then {player removeItem _x;};
} forEach (items player);

titleText [format [localize "STR_Ziptie_YouDisarmed",_by getVariable ["realname",name _by]],"PLAIN"];
[] call SOCK_fnc_updateRequest; //Save the gear now
