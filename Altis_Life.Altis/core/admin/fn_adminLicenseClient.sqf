#include "..\..\script_macros.hpp"
/*
    File: fn_adminLicenseClient.sqf

    Description:
    Runs on the player whose licenses an admin is viewing / changing in the
    admin menu's License Menu. Sent by TON_fnc_adminLicense on the server
    (after it checked the admin's level), so it's only accepted from the server.
    Gives or removes the license (and saves it), then sends this player's
    licenses back to the admin.

    PARAMETERS:
        0: OBJECT - The admin
        1: STRING - "query", "give" or "remove"
        2: STRING - License class (Config_Licenses.hpp), for give / remove
        3: STRING - Side the admin picked ("civ", "cop", "med"); ignored if it isn't this player's side now
*/
params [
    ["_admin",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_license","",[""]],
    ["_side","",[""]],
    ["_reply","",[""]] //"sa" = reply to the Super Admin Menu (life_fnc_saPanelData)
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (isNull _admin) exitWith {};

private _flag = switch (playerSide) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};};
if (!(_side isEqualTo "") && {!(_side isEqualTo _flag)}) exitWith {}; //Switched side meanwhile (the server handles other sides)

if (_mode in ["give","remove"]) then {
    //Only licenses for this player's side
    if !(isClass (missionConfigFile >> "Licenses" >> _license)) exitWith {};
    if !(M_CONFIG(getText,"Licenses",_license,"side") isEqualTo _flag) exitWith {};

    private _give = _mode isEqualTo "give";
    missionNamespace setVariable [LICENSE_VARNAME(_license,_flag),_give];
    [2] call SOCK_fnc_updatePartial;

    private _name = M_CONFIG(getText,"Licenses",_license,"displayName");
    if (isLocalized _name) then {_name = localize _name;};
    private _adminName = _admin getVariable ["realname",name _admin];
    hint format [localize (["STR_NOTF_AdminLicenseRemoved","STR_NOTF_AdminLicenseGiven"] select _give),_adminName,_name];
};

//Send this player's licenses back: [[class, has it], ...] for their side
private _entries = [];
{
    _entries pushBack [configName _x, LICENSE_VALUE(configName _x,_flag)];
} forEach (format ["getText(_x >> 'side') isEqualTo '%1'",_flag] configClasses (missionConfigFile >> "Licenses"));

if (_reply isEqualTo "sa") exitWith {["licenses",getPlayerUID player,_flag,_entries,false] remoteExecCall ["life_fnc_saPanelData",_admin];};
[player,_entries,_flag,false] remoteExecCall ["life_fnc_adminLicenseList",_admin];
