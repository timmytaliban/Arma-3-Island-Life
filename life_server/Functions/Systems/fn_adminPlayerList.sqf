#include "\life_server\script_macros.hpp"
/*
    File: fn_adminPlayerList.sqf

    Description:
    Super Admin Menu "All" player list: every player saved in the database,
    A-Z by name, with when they were last seen. Admin level 5 only, checked
    in the database. Sent back to life_fnc_adminPlayerList ("receive").

    PARAMETERS:
        0: OBJECT - The admin's unit
*/
#define MIN_ADMIN_LEVEL 3 //"All" (every saved player): admin level 3+ (mission: fn_adminPlayerList.sqf)

params [["_admin",objNull,[objNull]]];
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminPlayerList"] call TON_fnc_adminCheckLevel) exitWith {};

//Built with + (not format): the date pattern has % signs
private _query = "SELECT pid, name, DATE_FORMAT(last_seen,'%Y-%m-%d %H:%i') FROM players ORDER BY name";
private _rows = [_query,2,true] call DB_fnc_asyncCall;
if !(_rows isEqualType []) then {_rows = [];};

["receive",_rows] remoteExecCall ["life_fnc_adminPlayerList",owner _admin];
