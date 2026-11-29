#include "..\..\script_macros.hpp"
/*
    File: fn_wantedGrab.sqf
    Author: ColinM

    Description:
    Asks the server for the charges of the player selected in the Wanted
    menu's player list (2401). The reply goes to fn_wantedInfo.sqf.
*/
disableSerialization;
private _display = findDisplay 2400;
if (isNull _display) exitWith {};

private _data = lbData [2401,lbCurSel 2401];
if (_data isEqualTo "") exitWith {};
_data = parseSimpleArray _data; //[uid, name]
if !(_data isEqualType [] && {count _data isEqualTo 2}) exitWith {};

life_wanted_selected = _data;

private _charges = _display displayCtrl 2402;
lbClear _charges;
_charges lbAdd localize "STR_Wanted_Loading";
ctrlSetText [2403,""];

if (life_HC_isActive) then {
    [player,_data] remoteExec ["HC_fnc_wantedCrimes",HC_Life];
} else {
    [player,_data] remoteExec ["life_fnc_wantedCrimes",RSERV];
};
