#include "\life_server\script_macros.hpp"
/*
    File: fn_adminCompensate.sqf

    Description:
    Gives a player money from the admin menu's Comp panel. The money lives on the
    player's own machine, so after checking the admin level in the database the
    server tells that player's client to add it and save (life_fnc_adminCompReceive).
    Then everyone is told (ADMIN chat) who compensated who, how much and why, and it's
    written to the admin logs.
        Bank: every admin. Cash (also to yourself): admin level 3+.
        Justification: required below admin level 4.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player being compensated (can be the admin)
        2: NUMBER - Amount
        3: STRING - "cash" or "bank"
        4: STRING - Justification ("" = none, only allowed from admin level 4)
*/
//Keep in step with the mission (core/admin/fn_adminCompensate.sqf)
#define MIN_ADMIN_LEVEL 1      //Bank
#define LEVEL_CASH_SELF 3      //Cash and To me
#define LEVEL_NO_REASON 4      //Justification optional

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_amount",0,[0]],
    ["_mode","cash",[""]],
    ["_reason","",[""]]
];

if (isNull _target || {!isPlayer _target}) exitWith {};
if (_amount <= 0 || {!(_mode in ["cash","bank"])}) exitWith {};
private _need = [MIN_ADMIN_LEVEL,LEVEL_CASH_SELF] select (_mode isEqualTo "cash");
if !([_admin,_need,"TON_fnc_adminCompensate"] call TON_fnc_adminCheckLevel) exitWith {};

//Justification: no < > & (they'd break the chat / log formatting), at most 150 characters
_reason = toString ((toArray _reason) - [60,62,38]);
while {(_reason select [0,1]) isEqualTo " "} do {_reason = _reason select [1];};
_reason = _reason select [0,150];
private _missingReason = false;
if (_reason isEqualTo "") then {
    private _row = [format ["SELECT adminlevel FROM players WHERE pid='%1'",getPlayerUID _admin],2] call DB_fnc_asyncCall;
    private _level = _row param [0,0];
    if (_level isEqualType "") then {_level = parseNumber _level;};
    _missingReason = _level < LEVEL_NO_REASON; //Below 4: a justification is needed
};
if (_missingReason) exitWith {diag_log format ["TON_fnc_adminCompensate: %1 (%2) gave no justification",name _admin,getPlayerUID _admin];};

private _adminName = _admin getVariable ["realname",name _admin];
private _targetName = _target getVariable ["realname",name _target];

[_adminName,_amount,_mode] remoteExecCall ["life_fnc_adminCompReceive",owner _target];

[_admin,"Comp",_target,format ["Gave $%1 (%2)%3",[_amount] call life_fnc_numberText,_mode,["",format [" | Reason: %1",_reason]] select !(_reason isEqualTo "")]] call TON_fnc_adminLogWrite;
if (_reason isEqualTo "") then {
    [4,"STR_ANOTF_Compensated",true,[_adminName,_targetName,[_amount] call life_fnc_numberText]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
} else {
    [4,"STR_ANOTF_CompensatedReason",true,[_adminName,_targetName,[_amount] call life_fnc_numberText,_reason]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};
