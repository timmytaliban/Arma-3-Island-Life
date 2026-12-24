#include "..\..\script_macros.hpp"
/*
    File: fn_adminPlayerInfo.sqf

    Description:
    The Super Admin Menu's Player Information panel (centre): the selected
    player's saved record, read from the database (TON_fnc_adminPlayerInfo),
    so it works for online and offline players.
        Top      - Name, Steam ID and Steam name in read-only boxes (select + Ctrl+C to copy)
        General  - gang, status ("Online: (SIDE)" in the side's colour), other names, cash, bank, wanted,
                   admin / donor level (admin level 3+ only), first joined, last seen
        Side     - only the side picked in the title bar dropdown (life_sa_side):
                   Civilian: saved life, arrested, last position, health / hunger / thirst, playtime, vehicles, licenses
                   BLUFOR:   level, blacklisted, health / hunger / thirst, playtime, vehicles, licenses
                   INDEP:    level, health / hunger / thirst, playtime, vehicles, licenses
    For online players these are the last SAVED values.

    PARAMETERS:
        0: STRING - "select"  A player was selected in the list: ask the server for their record
                              (and refresh the License / Items panel if one is open)
                    "receive" From the server (1: STRING - UID, 2: ARRAY - record, [] = not found)
                    "render"  Show life_sa_record (e.g. the side dropdown changed)
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level (commands / panels check their own level)
#define LABEL "#B5B5B5"
//Side colours, same as the circle by the side dropdown (fn_adminMenuPanel.sqf)
#define COLOUR_COP "#3380FF"
#define COLOUR_MED "#33D94D"
#define COLOUR_CIV "#B34DE6"
#define LEVELS_SEEN_AT 3 //Admin / donor level shown to admin level 3+

disableSerialization;
params [["_mode","",[""]],["_uid","",[""]],["_record",[],[[]]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _info = _display displayCtrl 3103;

private _fnc_show = {
    params ["_text"];
    _info ctrlSetStructuredText parseText _text;
    private _pos = ctrlPosition _info;
    _pos set [3,(ctrlTextHeight _info) max (0.6 * safezoneH)];
    _info ctrlSetPosition _pos;
    _info ctrlCommit 0;
};

switch (_mode) do {
    case "select": {
        if (missionNamespace getVariable ["life_sa_noReload",false]) exitWith {}; //List refilled, same player
        private _list = _display displayCtrl 3102;
        private _sel = lbCurSel _list;
        if (_sel < 0) exitWith {};
        private _selUid = _list lbData _sel;
        if (_selUid isEqualTo "") exitWith {};

        life_sa_selected = _selUid;
        //Online: the side dropdown switches to the side they're playing (set before the dropdown, so it doesn't reload anything twice)
        private _onUnit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _selUid},objNull];
        if !(isNull _onUnit) then {
            private _onSide = switch (side _onUnit) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};};
            if !(_onSide isEqualTo life_sa_side) then {
                life_sa_side = _onSide;
                ["sides"] call life_fnc_adminMenuPanel; //Dropdown + coloured circle
            };
        };
        life_sa_record = [];
        (_display displayCtrl 3112) ctrlSetText "";
        (_display displayCtrl 3114) ctrlSetText _selUid;
        (_display displayCtrl 3118) ctrlSetText "";
        [format ["<t color='#9A9A9A'>%1</t>",localize "STR_ANOTF_Query"]] call _fnc_show;
        [player,_selUid] remoteExec ["TON_fnc_adminPlayerInfo",RSERV];
        //Online: their own game sends live info (Steam name, virtual items) to fn_adminInfo.sqf
        life_sa_live = [];
        private _liveUnit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _selUid},objNull];
        if !(isNull _liveUnit) then {[player] remoteExec ["TON_fnc_player_query",_liveUnit];};
        //Admin menu panels shown here that use the selected player
        if (life_admin_compMode) then {["select"] spawn life_fnc_adminCompensate;};
        if (life_admin_jailMode) then {["select"] call life_fnc_adminJail;};
        [] call life_fnc_adminStatus;

        switch (life_sa_panel) do {
            case "licenses": {["refresh"] call life_fnc_adminLicenses;};
            case "items":    {["refresh"] call life_fnc_adminPlayerItems;};
            case "vehicles": {["refresh"] call life_fnc_adminVehicles;};
            case "houses":   {["refresh"] call life_fnc_adminHouses;};
            case "edit":     {["refresh"] call life_fnc_adminEdit;}; //"Querying..." until the record arrives
        };
    };

    case "receive": {
        if !(_uid isEqualTo life_sa_selected) exitWith {}; //Another player was selected meanwhile
        if (_record isEqualTo []) exitWith {
            life_sa_record = [];
            [format ["<t color='#FF4D4D'>%1</t>",localize "STR_SA_NotFound"]] call _fnc_show;
        };
        life_sa_record = _record;
        if (life_sa_panel isEqualTo "edit") then {["refresh"] call life_fnc_adminEdit;};
        ["render"] call life_fnc_adminPlayerInfo;
    };

    case "render": {
        if (life_sa_record isEqualTo []) exitWith {};
        _uid = life_sa_selected;
        life_sa_record params ["_name","_aliases","_cash","_bank","_copLvl","_medLvl","_adminLvl","_donorLvl","_blacklist","_arrested","_civAlive","_civPos",
            "_licenses","_stats","_playtime","_created","_lastSeen","_vehicles"]; //(18: saved gear per side)

        //Copyable boxes
        (_display displayCtrl 3112) ctrlSetText _name;
        (_display displayCtrl 3114) ctrlSetText _uid;

        //--- Helpers
        private _fnc_clean = {params ["_t"]; toString ((toArray (str _t)) - [60,62,38,34])}; //No < > & " (would break the formatting)
        private _fnc_line = {params ["_label","_value"]; format ["<t color='%1'>%2</t> %3<br/>",LABEL,_label,_value]};
        private _fnc_header = { //Side title in the side's colour; orange warning next to it if they're not online on this side (_liveSide)
            params ["_text","_colour"];
            private _warn = if (_liveSide) then {""} else {format ["  <t size='0.8' font='RobotoCondensed' color='#FFB347'>%1</t>",localize "STR_SA_WrongSideWarn"]};
            format ["<br/><t size='1.1' font='RobotoCondensedBold' color='%3'>%1</t>%2<br/>",_text,_warn,_colour]
        };
        private _fnc_yesNo = {
            params ["_yes","_yesIsBad"];
            format ["<t color='%1'>%2</t>",["#3BFF5C","#FF3B3B"] select (_yes isEqualTo _yesIsBad),localize (["STR_Global_No","STR_Global_Yes"] select _yes)]
        };
        private _fnc_money = {params ["_n"]; format ["$%1",[_n] call life_fnc_numberText]};
        private _fnc_time = { //Minutes -> "12h 05m"
            params ["_mins"];
            if !(_mins isEqualType 0) exitWith {"-"};
            private _m = round _mins;
            format ["%1h %2%3m",floor (_m / 60),["","0"] select ((_m mod 60) < 10),_m mod 60]
        };
        private _fnc_stats = { //[hunger, thirst, damage]
            params ["_s"];
            _s params [["_hunger",100,[0]],["_thirst",100,[0]],["_damage",0,[0]]];
            format ["%1 %2%3  |  %4 %5%3  |  %6 %7%3",
                localize "STR_SA_Health",round ((1 - _damage) * 100),"%",
                localize "STR_SA_Hunger",round _hunger,
                localize "STR_SA_Thirst",round _thirst]
        };
        private _fnc_licenses = { //Names of the licenses they have for that side, A-Z
            params ["_saved","_flag"];
            private _owned = (_saved select {_x param [1,false]}) apply {_x select 0};
            private _names = [];
            {
                if ((LICENSE_VARNAME(configName _x,_flag)) in _owned) then {
                    private _n = getText (_x >> "displayName");
                    if (isLocalized _n) then {_n = localize _n;};
                    _names pushBack _n;
                };
            } forEach (format ["getText(_x >> 'side') isEqualTo '%1'",_flag] configClasses (missionConfigFile >> "Licenses"));
            _names sort true;
            if (_names isEqualTo []) exitWith {format ["<t color='#9A9A9A'>%1</t><br/>",localize "STR_Admin_LicenseEmpty"]};
            private _out = "";
            {_out = _out + format ["  - %1<br/>",_x];} forEach _names;
            _out
        };

        //--- Online status
        private _unit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
        //Online and playing the side picked? If not, the side's title and the inventory get an orange warning
        private _playing = if (isNull _unit) then {""} else {switch (side _unit) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};}};
        private _liveSide = _playing isEqualTo life_sa_side;
        //Wanted (and bounty), from their record
        (life_sa_record param [19,[false,0]]) params [["_isWanted",false],["_bounty",0]];
        private _wantedText = if (_isWanted) then {format ["<t color='#FF3B3B'>%1 ($%2)</t>",localize "STR_Global_Yes",[_bounty] call life_fnc_numberText]} else {format ["<t color='#3BFF5C'>%1</t>",localize "STR_Global_No"]};
        //"Online: (BLUFOR)", the side in its colour (same colours as the side titles and the title bar's circle)
        private _status = if (isNull _unit) then {
            format ["<t color='#9A9A9A'>%1</t>",localize "STR_SA_Offline"]
        } else {
            (switch (side group _unit) do {
                case west: {["STR_Admin_LicenseSideCop",COLOUR_COP]};
                case independent: {["STR_Admin_LicenseSideMed",COLOUR_MED]};
                default {["STR_Admin_LicenseSideCiv",COLOUR_CIV]};
            }) params ["_sideKey","_sideColour"];
            format ["<t color='#3BFF5C'>%1</t> <t color='%2'>(%3)</t>",localize "STR_SA_OnlineLabel",_sideColour,localize _sideKey]
        };

        //Steam name box: only known while they're online (their game sends it)
        (_display displayCtrl 3118) ctrlSetText (if ((life_sa_live param [0,""]) isEqualTo _uid) then {life_sa_live select 1} else {
            localize (["STR_SA_SteamOffline","STR_ANOTF_Query"] select !(isNull _unit))
        });

        //--- General (Name, Steam ID and Steam name are in the boxes above)
        private _otherNames = (_aliases apply {[_x] call _fnc_clean}) select {!(_x isEqualTo ([_name] call _fnc_clean))};
        private _gang = life_sa_record param [20,""];
        private _general = ([localize "STR_Admin_InfoGang",[format ["<t color='#9A9A9A'>%1</t>",localize "STR_Admin_LicenseEmpty"],[_gang] call _fnc_clean] select !(_gang isEqualTo "")] call _fnc_line)
            + ([localize "STR_SA_Status",_status] call _fnc_line)
            + ([localize "STR_SA_Aliases",[_otherNames joinString ", ",localize "STR_Admin_LicenseEmpty"] select (_otherNames isEqualTo [])] call _fnc_line)
            + ([localize "STR_SA_Cash",[_cash] call _fnc_money] call _fnc_line)
            + ([localize "STR_SA_Bank",[_bank] call _fnc_money] call _fnc_line)
            + ([localize "STR_SA_Wanted",_wantedText] call _fnc_line);
        //Admin / donor level: admin level 3+ only
        if (FETCH_CONST(life_adminlevel) >= LEVELS_SEEN_AT) then {
            _general = _general
                + ([localize "STR_SA_AdminLevel",_adminLvl] call _fnc_line)
                + ([localize "STR_SA_DonorLevel",_donorLvl] call _fnc_line);
        };
        _general = _general
            + ([localize "STR_SA_FirstJoined",[_created] call _fnc_clean] call _fnc_line)
            + ([localize "STR_SA_LastSeen",[_lastSeen] call _fnc_clean] call _fnc_line);
        if !(isNull _unit) then {_general = _general + format ["<t color='#9A9A9A' size='0.8'>%1</t><br/>",localize "STR_SA_SavedNote"];};

        //--- The side picked. Playtime is saved as [BLUFOR, INDEP, Civilian]
        _licenses params [["_civLic",[]],["_copLic",[]],["_medLic",[]]];
        _stats params [["_civStats",[]],["_copStats",[]],["_medStats",[]]];
        _playtime params [["_copTime",0],["_medTime",0],["_civTime",0]];
        _vehicles params [["_civVeh",0],["_copVeh",0],["_medVeh",0]];
        private _licLabel = format ["<t color='%1'>%2</t><br/>",LABEL,localize "STR_Police_DbLicensesLabel"];

        private _side = switch (life_sa_side) do {
            case "cop": {
                ([localize "STR_Admin_LicenseSideCop",COLOUR_COP] call _fnc_header)
                + ([localize "STR_SA_Level",_copLvl] call _fnc_line)
                + ([localize "STR_SA_Blacklisted",[_blacklist,true] call _fnc_yesNo] call _fnc_line)
                + ([localize "STR_SA_Stats",[_copStats] call _fnc_stats] call _fnc_line)
                + ([localize "STR_SA_Playtime",[_copTime] call _fnc_time] call _fnc_line)
                + ([localize "STR_SA_Vehicles",_copVeh] call _fnc_line)
                + _licLabel + ([_copLic,"cop"] call _fnc_licenses)
            };
            case "med": {
                ([localize "STR_Admin_LicenseSideMed",COLOUR_MED] call _fnc_header)
                + ([localize "STR_SA_Level",_medLvl] call _fnc_line)
                + ([localize "STR_SA_Stats",[_medStats] call _fnc_stats] call _fnc_line)
                + ([localize "STR_SA_Playtime",[_medTime] call _fnc_time] call _fnc_line)
                + ([localize "STR_SA_Vehicles",_medVeh] call _fnc_line)
                + _licLabel + ([_medLic,"med"] call _fnc_licenses)
            };
            default {
                private _posText = if (count _civPos >= 2 && {(_civPos select 0) isEqualType 0}) then {format ["%1 %2",localize "STR_SA_Grid",mapGridPosition _civPos]} else {"-"};
                ([localize "STR_Admin_LicenseSideCiv",COLOUR_CIV] call _fnc_header)
                + ([localize "STR_SA_Alive",[_civAlive,false] call _fnc_yesNo] call _fnc_line)
                + ([localize "STR_SA_Arrested",[_arrested,true] call _fnc_yesNo] call _fnc_line)
                + ([localize "STR_SA_Position",_posText] call _fnc_line)
                + ([localize "STR_SA_Stats",[_civStats] call _fnc_stats] call _fnc_line)
                + ([localize "STR_SA_Playtime",[_civTime] call _fnc_time] call _fnc_line)
                + ([localize "STR_SA_Vehicles",_civVeh] call _fnc_line)
                + _licLabel + ([_civLic,"civ"] call _fnc_licenses)
            };
        };

        //--- Inventory for the side picked: virtual items, then Arma gear. Live if they're online and playing that side
        //(their game sent it: life_sa_live, fn_adminInfo.sqf), otherwise as last saved for that side
        private _sideIndex = ["civ","cop","med"] find life_sa_side;
        private _savedGear = (life_sa_record param [18,[]]) param [_sideIndex,[]];
        //(_playing / _liveSide: worked out with the online status above)
        private _liveInv = _liveSide && {(life_sa_live param [0,""]) isEqualTo _uid};
        private _inv = if (_liveInv) then {
            [life_sa_live select 4,[_unit] call life_fnc_adminGearClasses,[life_sa_live select 2,life_sa_live select 3]] call life_fnc_adminInvText
        } else {
            [(_savedGear param [16,[]]) select {_x isEqualType []},[_savedGear] call life_fnc_adminGearClasses] call life_fnc_adminInvText
        };
        private _invNote = format ["<t color='#9A9A9A' size='0.8'>%1</t><br/>",localize (["STR_SA_InvSaved","STR_SA_InvLive"] select _liveInv)];
        if !(_liveSide) then {_invNote = _invNote + format ["<t color='#FFB347' size='0.8'>%1</t><br/>",localize "STR_SA_WrongSideWarn"];};

        [format ["<t size='0.9'>%1%2<br/>%3%4</t>",_general,_side,_invNote,_inv]] call _fnc_show;
    };
};
