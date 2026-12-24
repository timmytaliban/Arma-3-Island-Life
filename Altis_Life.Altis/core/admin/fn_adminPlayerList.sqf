#include "..\..\script_macros.hpp"
/*
    File: fn_adminPlayerList.sqf

    Description:
    The Super Admin Menu's player list (right, 3102).
        Online - players in the server now: "Name - Civ"
        All    - everyone saved in the database, A-Z (from the server,
                 TON_fnc_adminPlayerList). Online ones are green.
    The Name / Steam ID button (3115) picks what the list shows and the search
    box (3107) searches, as you type.
    Selecting a player loads their record in the centre (fn_adminPlayerInfo.sqf).

    PARAMETERS:
        0: STRING - "online"  Show online players
                    "all"     Ask the server for every saved player
                    "fill"    Fill the list from life_sa_rows using the search box
                    "receive" From the server (1: ARRAY - [[uid, name, last seen], ...])
                    "searchby" Switch between showing / searching names and Steam IDs
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level (commands / panels check their own level)

disableSerialization;
params [["_mode","",[""]],["_data",[],[[]]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3102;
private _count = _display displayCtrl 3108;

//Players in the server now (not headless clients): [uid, side label]
private _online = (allPlayers select {!(_x isKindOf "HeadlessClient_F")}) apply {
    [getPlayerUID _x, _x getVariable ["realname",name _x], switch (side _x) do {case west: {"Cop"}; case independent: {"Medic"}; case civilian: {"Civ"}; default {"?"};}]
};

//Which of Online / All is active: white text on the active one, grey on the other
private _fnc_buttons = {
    (_display displayCtrl 3105) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (life_sa_listMode isEqualTo "online"));
    (_display displayCtrl 3106) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (life_sa_listMode isEqualTo "all"));
};

switch (_mode) do {
    case "online": {
        life_sa_listMode = "online";
        call _fnc_buttons;
        //[uid, name, side text, online, tooltip], A-Z by name
        life_sa_rows = _online apply {[_x select 0,_x select 1,_x select 2,true,_x select 0]};
        life_sa_rows = [life_sa_rows,[],{toLower (_x select 1)},"ASCEND"] call BIS_fnc_sortBy;
        _count ctrlSetText format [localize "STR_SA_CountOnline",count life_sa_rows];
        ["fill"] call life_fnc_adminPlayerList;
    };

    case "all": {
        if (FETCH_CONST(life_adminlevel) < 3) exitWith {}; //Every saved player: admin level 3+ (button greyed out below, fn_adminMenu.sqf)
        life_sa_listMode = "all";
        call _fnc_buttons;
        lbClear _list;
        _list lbAdd localize "STR_ANOTF_Query";
        _count ctrlSetText "";
        [player] remoteExec ["TON_fnc_adminPlayerList",RSERV];
    };

    case "receive": {
        if !(life_sa_listMode isEqualTo "all") exitWith {}; //Switched back to Online meanwhile
        private _onlineUIDs = _online apply {_x select 0};
        life_sa_rows = _data apply {
            _x params [["_uid","",[""]],["_name","",[""]],["_seen","",[""]]];
            private _isOnline = _uid in _onlineUIDs;
            [_uid,_name,"",_isOnline,format ["%1  |  %2 %3",_uid,localize "STR_SA_LastSeen",_seen]]
        };
        _count ctrlSetText format [localize "STR_SA_CountAll",count life_sa_rows,{_x select 3} count life_sa_rows];
        ["fill"] call life_fnc_adminPlayerList;
    };

    case "searchby": {
        life_sa_searchBy = ["uid","name"] select (life_sa_searchBy isEqualTo "uid");
        (_display displayCtrl 3115) ctrlSetText localize (["STR_SA_ByName","STR_SA_ByUID"] select (life_sa_searchBy isEqualTo "uid"));
        ["fill"] call life_fnc_adminPlayerList;
    };

    case "fill": {
        private _search = toLower ctrlText (_display displayCtrl 3107);
        lbClear _list;
        private _reselect = -1;
        {
            _x params ["_uid","_name","_side","_isOnline","_tooltip"];
            //Shows and searches names or Steam IDs (the Name / Steam ID button)
            private _shown = [_name,_uid] select (life_sa_searchBy isEqualTo "uid");
            if (_search isEqualTo "" || {_search in toLower _shown}) then {
                private _index = _list lbAdd ([_shown,format ["%1 - %2",_shown,_side]] select !(_side isEqualTo ""));
                _list lbSetData [_index,_uid];
                _list lbSetTooltip [_index,[_tooltip,_name] select (life_sa_searchBy isEqualTo "uid")]; //Showing Steam IDs: hover for the name
                if (_isOnline && {life_sa_listMode isEqualTo "all"}) then {_list lbSetColor [_index,[0.3,1,0.4,1]];};
                if (_uid isEqualTo life_sa_selected) then {_reselect = _index;};
            };
        } forEach life_sa_rows;
        if (lbSize _list isEqualTo 0) then {_list lbAdd localize "STR_Wanted_NoPlayers";};
        if (_reselect > -1) then {life_sa_noReload = true; _list lbSetCurSel _reselect; life_sa_noReload = false;}; //Keep the selection, without reloading the record

        //Refresh button (fn_adminReload.sqf): select the player who was selected before (loads their record)
        private _reload = missionNamespace getVariable ["life_sa_reload",[]];
        if !(_reload isEqualTo []) then {
            life_sa_reload = [];
            private _uid = _reload param [0,""];
            if !(_uid isEqualTo "") then {
                for "_i" from 0 to ((lbSize _list) - 1) do {
                    if ((_list lbData _i) isEqualTo _uid) exitWith {_list lbSetCurSel _i;};
                };
            };
        };
    };
};
