#include "..\..\script_macros.hpp"
/*
    File: fn_adminEdit.sqf

    Description:
    The Super Admin Menu's single-value commands (centre), for the player
    selected on the right, online or offline:
        "coplevel"  Set Cop Level   (0 - 7)  dropdown + Set. Applies next time they join BLUFOR
        "medlevel"  Set Indep Level (0 - 5)  dropdown + Set. Applies next time they join INDEP
        "adminlevel" Set Admin Level (0 - 5) dropdown + Set. Applies next time they join (admin level 5)
        "bank"      Set Bank Money           amount + Set. Replaces the amount (not added)
        "cash"      Set Cash Money           amount + Set. Replaces the amount (not added)
        "blacklist" Blacklist from BLUFOR    Blacklist / Remove Blacklist
    Shows the current value from their saved record (life_sa_record).
    Changes go through the server (TON_fnc_adminPlayerEdit, level 5), which
    sends back the updated record.

    PARAMETERS:
        0: STRING - "toggle"  Open / close (1: STRING - one of the commands above)
                    "refresh" Show the selected player's current value
                    "set"     Set the level / amount
                    "blacklistOn" / "blacklistOff"
        1: STRING - Command (for "toggle")
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level (commands / panels check their own level)
#define MAX_MONEY 999999999

disableSerialization;
params [["_mode","",[""]],["_type","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _info = _display displayCtrl 3150;
private _combo = _display displayCtrl 3151;
private _edit = _display displayCtrl 3152;

//[header, which controls (level dropdown, amount box, Set, blacklist buttons)]
private _fnc_setup = {
    private _isLevel = life_sa_editMode in ["coplevel","medlevel","adminlevel"];
    private _isMoney = life_sa_editMode in ["bank","cash"];
    private _isBlacklist = life_sa_editMode isEqualTo "blacklist";
    _combo ctrlShow _isLevel;
    _edit ctrlShow _isMoney;
    (_display displayCtrl 3153) ctrlShow (_isLevel || _isMoney);
    (_display displayCtrl 3157) ctrlShow _isMoney; //Add Money
    (_display displayCtrl 3158) ctrlShow _isMoney; //Remove Money
    //Set: half width next to Add Money for money, full width for levels
    private _setPos = ctrlPosition (_display displayCtrl 3153);
    _setPos set [2,[0.368,0.12] select _isMoney]; //Money: Set | Add Money | Remove Money
    _setPos set [2,(_setPos select 2) * safezoneW];
    (_display displayCtrl 3153) ctrlSetPosition _setPos;
    (_display displayCtrl 3153) ctrlCommit 0;
    (_display displayCtrl 3156) ctrlShow _isBlacklist;
    (_display displayCtrl 3154) ctrlShow _isBlacklist;

    (_display displayCtrl 3109) ctrlSetText localize (switch (life_sa_editMode) do {
        case "coplevel": {"STR_SA_SetCopLevel"};
        case "medlevel": {"STR_SA_SetMedLevel"};
        case "adminlevel": {"STR_SA_SetAdminLevel"};
        case "bank": {"STR_SA_SetBank"};
        case "cash": {"STR_SA_SetCash"};
        default {"STR_SA_Blacklist"};
    });

    if (_isLevel) then {
        lbClear _combo;
        for "_i" from 0 to ([5,7] select (life_sa_editMode isEqualTo "coplevel")) do { //Database: coplevel 0-7, mediclevel 0-5, adminlevel 0-5
            private _index = _combo lbAdd str _i;
            _combo lbSetValue [_index,_i];
        };
    };
    _edit ctrlSetText "";
};

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "edit" && {life_sa_editMode isEqualTo _type}) exitWith {["info"] call life_fnc_adminMenuPanel;};
        if !(_type in ["coplevel","medlevel","adminlevel","bank","cash","blacklist"]) exitWith {};
        life_sa_editMode = _type; //Before the panel opens, so the command shows green
        ["edit"] call life_fnc_adminMenuPanel;
        call _fnc_setup;
        ["refresh"] call life_fnc_adminEdit;
    };

    case "refresh": {
        if !(life_sa_panel isEqualTo "edit") exitWith {};
        private _label = "#B5B5B5";
        if (life_sa_selected isEqualTo "") exitWith {_info ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_SelectPlayer"];};
        if (life_sa_record isEqualTo []) exitWith {_info ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_Query"];};

        life_sa_record params ["_name","","_cash","_bank","_copLvl","_medLvl","_adminLvl","","_blacklist"];
        private _online = (allPlayers findIf {getPlayerUID _x isEqualTo life_sa_selected}) > -1;
        private _cleanName = toString ((toArray _name) - [60,62,38]);

        private _current = switch (life_sa_editMode) do {
            case "coplevel": {str _copLvl};
            case "medlevel": {str _medLvl};
            case "adminlevel": {str _adminLvl};
            case "bank": {format ["$%1",[_bank] call life_fnc_numberText]};
            case "cash": {format ["$%1",[_cash] call life_fnc_numberText]};
            default {format ["<t color='%1'>%2</t>",["#3BFF5C","#FF3B3B"] select _blacklist,localize (["STR_Global_No","STR_Global_Yes"] select _blacklist)]};
        };
        private _note = switch (life_sa_editMode) do {
            case "coplevel";
            case "medlevel": {localize "STR_SA_LevelNote"};
            case "adminlevel": {localize (["STR_SA_AdminLevelNote","STR_SA_AdminLevelSelf"] select (life_sa_selected isEqualTo getPlayerUID player))};
            case "bank";
            case "cash": {localize (["STR_SA_MoneyNoteOffline","STR_SA_MoneyNoteOnline"] select _online)};
            default {localize "STR_SA_BlacklistNote"};
        };

        _info ctrlSetStructuredText parseText format [
            "<t size='0.9'><t color='%1'>%2</t> %3<br/><t color='%1'>%4</t> %5<br/><t color='#9A9A9A' size='0.85'>%6</t></t>",
            _label,localize "STR_Admin_InfoName",_cleanName,
            localize (switch (life_sa_editMode) do {
                case "coplevel": {"STR_SA_CurrentCopLevel"};
                case "medlevel": {"STR_SA_CurrentMedLevel"};
                case "adminlevel": {"STR_SA_CurrentAdminLevel"};
                case "bank": {"STR_Admin_MoneyCurrentBank"};
                case "cash": {"STR_Admin_MoneyCurrentCash"};
                default {"STR_SA_CurrentBlacklist"};
            }),_current,_note
        ];

        //Level dropdown starts on their current level
        if (life_sa_editMode in ["coplevel","medlevel","adminlevel"]) then {
            _combo lbSetCurSel (switch (life_sa_editMode) do {case "coplevel": {_copLvl}; case "adminlevel": {_adminLvl}; default {_medLvl};});
        };
    };

    case "set";
    case "add";
    case "remove": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        //Fail-safe: not your own admin level (no locking yourself out). The server refuses it too
        if (life_sa_editMode isEqualTo "adminlevel" && {life_sa_selected isEqualTo getPlayerUID player}) exitWith {hint localize "STR_SA_AdminLevelSelf";};
        private _value = -1;
        if (life_sa_editMode in ["coplevel","medlevel","adminlevel"]) then {
            if (lbCurSel _combo >= 0) then {_value = _combo lbValue (lbCurSel _combo);};
        } else {
            private _text = ctrlText _edit;
            if ([_text] call TON_fnc_isnumber) then {_value = round (parseNumber _text);};
            if (_value > MAX_MONEY) then {_value = -1;};
        };
        if (_value < 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        private _action = switch (life_sa_editMode) do {
            case "coplevel": {"setCopLevel"};
            case "medlevel": {"setMedLevel"};
            case "adminlevel": {"setAdminLevel"};
            case "bank": {"setBank"};
            default {"setCash"};
        };
        if (_mode in ["add","remove"]) then {
            if !(life_sa_editMode in ["bank","cash"]) exitWith {_action = "";};
            _action = format ["%1%2",_mode,["Cash","Bank"] select (life_sa_editMode isEqualTo "bank")]; //addCash, removeBank, ...
        };
        _info ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_Query"];
        [player,life_sa_selected,life_sa_side,_action,[_value]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
        _edit ctrlSetText "";
    };

    case "blacklistOn";
    case "blacklistOff": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        _info ctrlSetStructuredText parseText format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_Query"];
        [player,life_sa_selected,life_sa_side,"blacklist",[_mode isEqualTo "blacklistOn"]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };
};
