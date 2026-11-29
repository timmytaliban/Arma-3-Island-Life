/*
    File: fn_policeDbNotes.sqf

    Description:
    Fills the Police Menu's Database Notes list (9956) for a player.
    Called with a record (fn_policeDbInfo.sqf), and sent by the server to
    every cop whenever a note is added, so everyone viewing that player
    sees it straight away. Newest note first: "[time] Officer: note", wrapped onto as
    many rows as it needs (alternating shade per note).

    PARAMETERS:
        0: STRING - UID
        1: ARRAY  - [[time, officer, text], ...] (oldest first)
*/
disableSerialization;
params [["_uid","",[""]],["_notes",[],[[]]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (!life_police_dbMode || {life_police_dbSelected isEqualTo []} || {!(_uid isEqualTo (life_police_dbSelected select 0))}) exitWith {};
private _display = findDisplay 9950;
if (isNull _display) exitWith {};

private _list = _display displayCtrl 9956;
lbClear _list;

if (_notes isEqualTo []) exitWith {
    private _index = _list lbAdd localize "STR_Police_DbNoNotes";
    _list lbSetColor [_index,[0.6,0.6,0.6,1]];
};

//Newest first (the server stores them oldest first)
private _newestFirst = +_notes;
reverse _newestFirst;

//List rows can't wrap, so split each note into rows that fit the list's width.
//Font / size must match DbNotes in police_menu.hpp (Life_RscListBox font, sizeEx 0.032)
#define NOTE_FONT "RobotoCondensed"
#define NOTE_SIZE 0.032
#define NOTE_INDENT "      "
private _maxWidth = ((ctrlPosition _list) select 2) - 0.03; //Leave room for the scrollbar

//Measures text with a hidden, off-screen text control in the same font / size as the list
//(ctrlTextWidth works on every Arma 3 version; getTextWidth doesn't exist on older ones)
private _measure = _display ctrlCreate ["Life_RscText",-1];
_measure ctrlSetFont NOTE_FONT;
_measure ctrlSetFontHeight NOTE_SIZE;
_measure ctrlSetPosition [-10,-10,10,0.05];
_measure ctrlCommit 0;
private _fnc_fits = {
    _measure ctrlSetText _this;
    (ctrlTextWidth _measure) <= _maxWidth
};
private _fnc_wrap = {
    params ["_text"];
    private _rows = [];
    private _current = "";
    {
        private _word = _x;
        private _try = [_current + " " + _word,_word] select (_current isEqualTo "");
        if (_try call _fnc_fits) then {
            _current = _try;
        } else {
            if !(_current isEqualTo "") then {_rows pushBack _current; _current = NOTE_INDENT;};
            //A single word too long for one row: break it up
            while {!((_current + _word) call _fnc_fits) && {count _word > 1}} do {
                private _cut = 1;
                while {_cut < count _word && {(_current + (_word select [0,_cut + 1])) call _fnc_fits}} do {_cut = _cut + 1;};
                _rows pushBack (_current + (_word select [0,_cut]));
                _current = NOTE_INDENT;
                _word = _word select [_cut];
            };
            _current = _current + _word;
        };
    } forEach (_text splitString " ");
    if !(_current isEqualTo "" || {_current isEqualTo NOTE_INDENT}) then {_rows pushBack _current;};
    _rows
};

{
    _x params [["_time","",[""]],["_officer","",[""]],["_text","",[""]]];
    private _full = format ["[%1] %2: %3",_time,_officer,_text];
    //Alternate the shade per note so it's clear where each one starts and ends
    private _colour = [[1,1,1,1],[0.8,0.85,0.9,1]] select (_forEachIndex mod 2);
    {
        private _index = _list lbAdd _x;
        _list lbSetColor [_index,_colour];
    } forEach ([_full] call _fnc_wrap);
} forEach _newestFirst;

ctrlDelete _measure;
