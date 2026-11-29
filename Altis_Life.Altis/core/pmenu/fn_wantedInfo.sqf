#include "..\..\script_macros.hpp"
/*
    File: fn_wantedInfo.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Shows the selected player's charges in the Wanted menu's centre list
    (2402), one selectable row per crime type ("2x Vehicular Manslaughter").
    Each row's data is the crime code, used by Pardon Charge (fn_pardon.sqf).

    PARAMETERS:
        0: ARRAY - [[crime string keys "STR_Crime_<code>", ...], bounty]
*/
disableSerialization;
private _data = param [0,[],[[]]];
private _display = findDisplay 2400;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 2402;

if !(_data isEqualType [] && {count _data > 1}) exitWith {
    lbClear _list;
    hint localize "STR_Cop_wantedList_FailedToFetch";
};

private _selectedCode = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
lbClear _list;

private _crimes = _data select 0;
private _done = [];
{
    private _crime = _x;
    if !(_crime in _done) then {
        _done pushBack _crime;
        //"STR_Crime_187V" -> "187V"
        private _code = if ((_crime select [0,10]) isEqualTo "STR_Crime_") then {_crime select [10]} else {_crime};
        private _name = if (isLocalized _crime) then {localize _crime} else {_crime};

        private _index = _list lbAdd format [localize "STR_Wanted_Count",{_x isEqualTo _crime} count _crimes,_name];
        _list lbSetData [_index,_code];
        if (_code isEqualTo _selectedCode) then {_list lbSetCurSel _index;};
    };
} forEach _crimes;

if (_crimes isEqualTo []) then {
    _list lbAdd localize "STR_Wanted_NoCharges";
};

ctrlSetText [2403,format [localize "STR_Wanted_Bounty",[_data select 1] call life_fnc_numberText]];
