#include "..\..\script_macros.hpp"
/*
    File: fn_wantedMenu.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Opens the Wanted menu (wanted_list.hpp) and connects to the APD.
    Only for cops, or admins who opened it from the admin menu (fn_adminWanted.sqf).

    PARAMETERS:
        0: STRING - "open"    Open the menu (default)
                    "refresh" Re-fetch the wanted list and the selected player's
                              charges (used after adding / pardoning)
*/
disableSerialization;
params [["_mode","open",[""]]];

if (!(playerSide isEqualTo west || {life_admin_wantedMode && {FETCH_CONST(life_adminlevel) >= 3}})) exitWith {};

//Asks the server (or headless client) for the online wanted players -> fn_wantedList.sqf
private _fnc_fetch = {
    if (life_HC_isActive) then {
        [player] remoteExec ["HC_fnc_wantedFetch",HC_Life];
    } else {
        [player] remoteExec ["life_fnc_wantedFetch",RSERV];
    };
};

if (_mode isEqualTo "refresh") exitWith {
    if (isNull (findDisplay 2400)) exitWith {};
    call _fnc_fetch;
    if !(life_wanted_selected isEqualTo []) then {[] spawn life_fnc_wantedGrab;};
};

createDialog "life_wanted_menu";

life_wanted_mode = "wanted";
life_wanted_cache = [];
life_wanted_selected = [];

//Right: every crime
private _crimeList = CONTROL(2400,2407);
lbClear _crimeList;
{
    _x params ["_name","_price","_code"];
    if (isLocalized _name) then {_name = localize _name;};
    private _index = _crimeList lbAdd format ["%1 - $%2 (%3)",_name,_price,_code];
    _crimeList lbSetData [_index,_code];
} forEach LIFE_SETTINGS(getArray,"crimes");

//Pardon buttons: cops rank 3+, or admins
private _canPardon = (FETCH_CONST(life_adminlevel) > 0) || {playerSide isEqualTo west && {FETCH_CONST(life_coplevel) >= 3}};
ctrlShow [2405,_canPardon];
ctrlShow [2410,_canPardon];

ctrlSetText [2404,"Establishing connection..."];
["wanted"] call life_fnc_wantedSwitch;
call _fnc_fetch;
