#include "..\..\script_macros.hpp"
/*
    File: fn_policeDatabase.sqf

    Description:
    The Police Menu's Database command. Shows a player list on the right
    (Online / Wanted Players) and, in the centre, the selected player's
    record: Name, Wanted, Home Owner, legal Licenses, Warrants, and the
    Notes cops have added this session.

    Records and notes come from the server (TON_fnc_policeDatabase), which
    only answers cops. Replies: fn_policeDbList.sqf (wanted players),
    fn_policeDbInfo.sqf (record), fn_policeDbNotes.sqf (notes updates).

    PARAMETERS:
        0: STRING - "toggle"  Open / close Database mode
                    "close"   Close Database mode (back to the wide info panel)
                    "online"  Player list: everyone online
                    "wanted"  Player list: wanted players (asks the server)
                    "fill"    Redraw the player list (keeps the selection)
                    "lookup"  Load the selected player's record
                    "addnote" Add the note in the text box to the selected player
*/
disableSerialization;
params [["_mode","",[""]]];

if !(playerSide isEqualTo west) exitWith {};
private _display = findDisplay 9950;
if (isNull _display) exitWith {};

switch (_mode) do {
    case "toggle": {
        if (life_police_dbMode) exitWith {["overview"] call life_fnc_policePlaceholder;}; //Back to the Overview
        ["database"] call life_fnc_policeSetPanel;
        life_police_dbSelected = [];
        lbClear (_display displayCtrl 9956);
        (_display displayCtrl 9954) ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_ANOTF_SelectPlayer"];
        ["online"] call life_fnc_policeDatabase;
    };

    case "close": {
        ["info"] call life_fnc_policeSetPanel;
    };

    case "online";
    case "wanted": {
        life_police_dbList = _mode;
        (_display displayCtrl 9960) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (_mode isEqualTo "online"));
        (_display displayCtrl 9961) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (_mode isEqualTo "wanted"));
        if (_mode isEqualTo "wanted") then {
            life_police_dbWanted = [];
            lbClear (_display displayCtrl 9959);
            (_display displayCtrl 9959) lbAdd localize "STR_Wanted_Loading";
            [player,"wanted"] remoteExec ["TON_fnc_policeDatabase",RSERV];
        } else {
            ["fill"] call life_fnc_policeDatabase;
        };
    };

    case "fill": {
        private _list = _display displayCtrl 9959;
        //[uid, name, label]
        private _rows = if (life_police_dbList isEqualTo "wanted") then {
            life_police_dbWanted apply {[_x select 0, _x select 1, _x select 1]}
        } else {
            (playableUnits select {isPlayer _x && {!(side _x isEqualTo west)}}) apply { //Civilians and medics (not cops)
                private _name = _x getVariable ["realname",name _x];
                private _side = switch (side _x) do {case west: {"Cop"}; case civilian: {"Civ"}; case independent: {"Medic"}; default {"Unknown"};};
                [getPlayerUID _x, _name, format ["%1 - %2",_name,_side]]
            }
        };

        lbClear _list;
        if (_rows isEqualTo []) exitWith {
            _list lbAdd localize (["STR_Wanted_NoPlayers","STR_Wanted_NoCriminals"] select (life_police_dbList isEqualTo "wanted"));
        };

        private _wantedUIDs = life_police_dbWanted apply {_x select 0};
        private _reselect = -1;
        {
            _x params ["_uid","_name","_label"];
            private _index = _list lbAdd _label;
            _list lbSetData [_index,str [_uid,_name]];
            if (_uid in _wantedUIDs) then {_list lbSetColor [_index,[1,0.35,0.35,1]];};
            if (!(life_police_dbSelected isEqualTo []) && {_uid isEqualTo (life_police_dbSelected select 0)}) then {_reselect = _index;};
        } forEach _rows;
        if (_reselect > -1) then {_list lbSetCurSel _reselect;};
    };

    case "lookup": {
        private _data = lbData [9959,lbCurSel 9959];
        if (_data isEqualTo "") exitWith {};
        _data = parseSimpleArray _data; //[uid, name]
        if !(_data isEqualType [] && {count _data isEqualTo 2}) exitWith {};

        life_police_dbSelected = _data;
        lbClear (_display displayCtrl 9956);
        (_display displayCtrl 9954) ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_Wanted_Loading"];
        [player,"lookup",_data select 0] remoteExec ["TON_fnc_policeDatabase",RSERV];
    };

    case "addnote": {
        if (life_police_dbSelected isEqualTo []) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        private _edit = _display displayCtrl 9957;
        private _text = ctrlText _edit;
        //Trim spaces
        while {(_text select [0,1]) isEqualTo " "} do {_text = _text select [1];};
        if (_text isEqualTo "") exitWith {hint localize "STR_Police_DbNoteEmpty";};

        [player,"addnote",life_police_dbSelected select 0,_text select [0,300]] remoteExec ["TON_fnc_policeDatabase",RSERV];
        _edit ctrlSetText "";
    };
};
