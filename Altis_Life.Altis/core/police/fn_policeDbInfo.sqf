#include "..\..\script_macros.hpp"
/*
    File: fn_policeDbInfo.sqf

    Description:
    Shows a player's record in the Police Menu's Database (9954), sent by
    TON_fnc_policeDatabase:
        Name, Wanted (yes/no), Home Owner (home license),
        Licenses (only legal ones, illegal = false in Config_Licenses.hpp),
        Bounty (under Wanted, N/A if not wanted), Warrants (the crimes they're wanted for),
        Vehicles (names of their civilian vehicles)
    and fills the Notes list (fn_policeDbNotes.sqf).
    The record panel scrolls if it's too long to fit.

    PARAMETERS:
        0: STRING - UID
        1: BOOL   - Wanted
        2: ARRAY  - Crime codes they're wanted for
        3: ARRAY  - Their civilian licenses from the database [[variable name, has it], ...]
        4: ARRAY  - Notes [[time, officer, text], ...]
        5: NUMBER - Total bounty
        6: ARRAY  - Civilian vehicles [[classname, plate, out of the garage], ...]
*/
disableSerialization;
params [
    ["_uid","",[""]],
    ["_wanted",false,[false]],
    ["_crimes",[],[[]]],
    ["_licenses",[],[[]]],
    ["_notes",[],[[]]],
    ["_bounty",0,[0]],
    ["_vehicles",[],[[]]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!life_police_dbMode || {life_police_dbSelected isEqualTo []} || {!(_uid isEqualTo (life_police_dbSelected select 0))}) exitWith {};
private _display = findDisplay 9950;
if (isNull _display) exitWith {};

private _fnc_yesNo = {
    params ["_yes","_yesIsBad"];
    private _good = [_yes, !_yes] select _yesIsBad;
    format ["<t color='%1'>%2</t>",["#FF3B3B","#3BFF5C"] select _good,localize (["STR_Global_No","STR_Global_Yes"] select _yes)]
};
private _fnc_line = {
    params ["_label","_value"];
    format ["<t color='#B5B5B5'>%1</t> %2<br/>",_label,_value]
};

//Licenses the player has, from the database
private _owned = (_licenses select {(_x param [1,false]) isEqualTo true || {(_x param [1,0]) isEqualTo 1}}) apply {toLower (_x select 0)};

//Legal civilian licenses they have, A-Z
private _legal = [];
private _homeOwner = false;
{
    private _var = toLower LICENSE_VARNAME(configName _x,"civ");
    if (_var in _owned) then {
        if ((configName _x) isEqualTo "home") then {_homeOwner = true;};
        if !(getNumber (_x >> "illegal") isEqualTo 1) then {
            private _name = getText (_x >> "displayName");
            if (isLocalized _name) then {_name = localize _name;};
            _legal pushBack _name;
        };
    };
} forEach ("getText(_x >> 'side') isEqualTo 'civ'" configClasses (missionConfigFile >> "Licenses"));
_legal sort true;

//Warrants: one line per crime type, "2x Robbery"
private _warrants = [];
private _done = [];
{
    private _code = _x;
    if !(_code in _done) then {
        _done pushBack _code;
        private _key = "STR_Crime_" + _code;
        _warrants pushBack format ["%1x %2",{_x isEqualTo _code} count _crimes,[_code,localize _key] select (isLocalized _key)];
    };
} forEach _crimes;

private _none = format ["<t color='#9A9A9A'>%1</t>",localize "STR_Admin_LicenseEmpty"];
private _list = {
    params ["_items"];
    if (_items isEqualTo []) exitWith {_none + "<br/>"};
    private _out = "";
    {_out = _out + format ["  • %1<br/>",_x];} forEach _items;
    _out
};

//Name built safely (names with < > & can't break the formatting)
private _name = life_police_dbSelected select 1;
private _nameText = text _name;
_nameText setAttributes ["size","1.15","font","RobotoCondensedBold"];

private _bountyText = if (_wanted) then {
    format ["<t color='#FF3B3B'>$%1</t>",[_bounty] call life_fnc_numberText]
} else {
    localize "STR_Police_DbNA"
};

//Vehicles: just the names, e.g. "Hatchback". (No plates yet: the saved plate number isn't on the vehicle in-game. Whether one is out isn't shown either)
private _vehLines = [];
{
    _x params [["_class","",[""]],["_plate","",[""]],["_out",false,[false]]];
    private _vName = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
    if (_vName isEqualTo "") then {_vName = _class;};
    private _vLine = _vName;
    _vehLines pushBack _vLine;
} forEach _vehicles;
_vehLines sort true; //A-Z, so the order doesn't give away which ones are out

private _info = _display displayCtrl 9954;
_info ctrlSetStructuredText composeText [
    _nameText, lineBreak,
    parseText (
        "<t size='0.85'>" +
        ([localize "STR_Police_DbWantedLabel",[_wanted,true] call _fnc_yesNo] call _fnc_line) +
        ([localize "STR_Police_DbBountyLabel",_bountyText] call _fnc_line) +
        ([localize "STR_Police_DbHomeLabel",[_homeOwner,false] call _fnc_yesNo] call _fnc_line) +
        format ["<t color='#B5B5B5'>%1</t><br/>",localize "STR_Police_DbLicensesLabel"] + ([_legal] call _list) +
        format ["<t color='#B5B5B5'>%1</t><br/>",localize "STR_Police_DbWarrantsLabel"] + ([_warrants] call _list) +
        format ["<t color='#B5B5B5'>%1</t><br/>",localize "STR_Police_DbVehiclesLabel"] + ([_vehLines] call _list) +
        "</t>"
    )
];

//Grow the text to fit so the panel can scroll (never smaller than the panel)
private _pos = ctrlPosition _info;
_pos set [3,(ctrlTextHeight _info) max (0.3 * safezoneH)];
_info ctrlSetPosition _pos;
_info ctrlCommit 0;

[_uid,_notes] call life_fnc_policeDbNotes;
