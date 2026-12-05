#include "..\..\script_macros.hpp"
/*
    File: fn_civInteractionMenu.sqf

    Description:
    Civilian player interaction menu (action key on another player, or while
    escorting someone). Same dialog as the cop menu (pInteraction_Menu).
        Restrain Player   - Zipties them (uses 1 Ziptie)
        Unrestrain Player - Frees them from zipties or police restraints
        Escort Player     - Like the police (Stop Escorting while escorting)
        Lie Down/Stand Up - Restrained player into / out of Acts_ExecutionVictim_Loop
        Disarm            - Primary, handgun, launcher, radio and GPS
        Put in Vehicle    - Passenger seat of the nearest car, helicopter or boat
    Buttons that can't be used right now are greyed out.
    Actions: fn_ziptieAction.sqf.

    PARAMETERS:
        0: OBJECT - The player (ignored while escorting: the escorted player)
*/
#define Btn1 37450
#define Btn2 37451
#define Btn3 37452
#define Btn4 37453
#define Btn5 37454
#define Btn6 37455
#define Btn7 37456
#define Btn8 37457

disableSerialization;
private _curTarget = param [0,objNull,[objNull]];
private _escorting = player getVariable ["isEscorting",false];
if (_escorting) then {_curTarget = player getVariable ["escortingPlayer",objNull];};

if (isNull _curTarget || {!isPlayer _curTarget} || {!alive _curTarget} || {_curTarget isEqualTo player}) exitWith {};
if (player distance _curTarget > 4) exitWith {};
if (player getVariable ["restrained",false] || {player getVariable ["playerSurrender",false]} || {life_istazed} || {life_isknocked}) exitWith {};

if (!dialog) then {
    createDialog "pInteraction_Menu";
};
private _display = findDisplay 37400;
if (isNull _display) exitWith {};
life_pInact_curTarget = _curTarget;

private _restrained = _curTarget getVariable ["restrained",false];
private _inVehicle = !(isNull objectParent _curTarget);
private _escorted = _curTarget getVariable ["Escorting",false];
private _down = _curTarget getVariable ["restrainedDown",false];
private _nearVehicle = !((nearestObjects [getPosATL player,["Car","Ship","Submarine","Air"],10]) isEqualTo []);

//[button, text, code, enabled]
private _buttons = [
    [Btn1, localize "STR_pInAct_Restrain", "[""restrain"",life_pInact_curTarget] call life_fnc_ziptieAction; closeDialog 0;",
        !_escorting && {!_restrained} && {!_inVehicle} && {(ITEM_VALUE("ziptie")) > 0}],
    [Btn2, localize "STR_pInAct_Unrestrain", "[""unrestrain"",life_pInact_curTarget] call life_fnc_ziptieAction; closeDialog 0;",
        _restrained && {!_inVehicle}],
    [Btn3, localize (["STR_pInAct_Escort","STR_pInAct_StopEscort"] select _escorting),
        (["[life_pInact_curTarget] call life_fnc_escortAction; closeDialog 0;","[] call life_fnc_stopEscorting; closeDialog 0;"] select _escorting),
        _escorting || {_restrained && {!_inVehicle} && {!_escorted}}],
    [Btn4, localize (["STR_pInAct_LieDown","STR_pInAct_StandUp"] select _down), "[""liedown"",life_pInact_curTarget] call life_fnc_ziptieAction; closeDialog 0;",
        !_escorting && {_restrained} && {!_inVehicle} && {!_escorted}],
    [Btn5, localize "STR_pInAct_Disarm", "[""disarm"",life_pInact_curTarget] call life_fnc_ziptieAction; closeDialog 0;",
        _restrained],
    [Btn6, localize "STR_pInAct_PutInVehicle", "[""putincar"",life_pInact_curTarget] call life_fnc_ziptieAction; closeDialog 0;",
        _restrained && {!_inVehicle} && {_nearVehicle}]
];
{
    _x params ["_idc","_text","_code","_enabled"];
    private _btn = _display displayCtrl _idc;
    _btn ctrlSetText _text;
    _btn buttonSetAction _code;
    _btn ctrlEnable _enabled;
    _btn ctrlShow true;
} forEach _buttons;
{(_display displayCtrl _x) ctrlShow false;} forEach [Btn7,Btn8];

//Why Restrain is greyed out
if (!_restrained && {(ITEM_VALUE("ziptie")) < 1}) then {
    (_display displayCtrl Btn1) ctrlSetTooltip localize "STR_Ziptie_NoZiptie";
};
