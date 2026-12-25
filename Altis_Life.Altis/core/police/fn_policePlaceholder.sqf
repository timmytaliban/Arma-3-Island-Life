#include "..\..\script_macros.hpp"
/*
    File: fn_policePlaceholder.sqf

    Description:
    Fills the Police Menu's information panel (9953) for the placeholder
    commands, so the layout can be seen before the real commands exist.

    PARAMETERS:
        0: STRING - "overview"    Officer name, rank and how many cops are on
                    "roster"      Every cop online and their rank
                    "placeholder" "Coming soon" page
        1: STRING - Command name (STR_ key), for "placeholder"
*/
disableSerialization;
params [["_mode","overview",[""]],["_name","",[""]]];

private _display = findDisplay 9950;
if (isNull _display) exitWith {};
if (life_police_dbMode || life_police_rvMode || life_police_patrolMode || life_police_esmsMode || life_police_logsMode) then {["info"] call life_fnc_policeSetPanel;}; //Any other command closes the open panel (Database, Revoke License, Patrol Missions, Emergency Status, Police Logs)
private _panel = _display displayCtrl 9953;
private _header = _display displayCtrl 9952;

private _cops = playableUnits select {side _x isEqualTo west};
private _fnc_line = {
    params ["_label","_value"];
    format ["<t color='#B5B5B5'>%1</t> %2<br/>",_label,_value]
};

switch (_mode) do {
    case "overview": {
        _header ctrlSetText localize "STR_Police_Cmd_Overview";
        _panel ctrlSetStructuredText parseText (
            "<t size='1.3' align='center' font='RobotoCondensedBold'>" + localize "STR_Police_Title" + "</t><br/><br/>" +
            ([localize "STR_Police_Officer",player getVariable ["realname",profileName]] call _fnc_line) +
            ([localize "STR_Police_Rank",FETCH_CONST(life_coplevel)] call _fnc_line) +
            ([localize "STR_Police_OnDuty",count _cops] call _fnc_line) +
            "<br/><t color='#9A9A9A' size='0.85'>" + localize "STR_Police_OverviewHint" + "</t>"
        );
    };

    case "roster": {
        _header ctrlSetText localize "STR_Police_Cmd_Roster";
        private _text = "";
        {
            _text = _text + format ["%1 <t color='#9A9A9A'>(%2 %3)</t><br/>",_x getVariable ["realname",name _x],localize "STR_Police_Rank",_x getVariable ["rank",0]];
        } forEach _cops;
        _panel ctrlSetStructuredText parseText _text;
    };

    default {
        private _title = if (isLocalized _name) then {localize _name} else {_name};
        _header ctrlSetText _title;
        _panel ctrlSetStructuredText parseText format [
            "<br/><br/><t size='1.3' align='center' font='RobotoCondensedBold'>%1</t><br/><br/><t align='center' color='#9A9A9A'>%2</t>",
            _title,localize "STR_Police_ComingSoon"
        ];
    };
};
