#include "\life_hc\hc_macros.hpp"
/*
    File: fn_wantedRemoveCrime.sqf

    This file is for Nanou's HeadlessClient.

    Description:
    Wanted menu "Pardon Charge": removes ONE charge of a crime from a
    player's wanted record and takes that crime's bounty off. If it was
    their last charge, they're taken off the wanted list.

    PARAMETERS:
        0: STRING - Player UID
        1: STRING - Crime code (Config_Master.hpp crimes[], e.g. "187V")
*/
params [
    ["_uid","",[""]],
    ["_code","",[""]]
];
if (_uid isEqualTo "" || {_code isEqualTo ""}) exitWith {};

private _queryResult = [format ["SELECT wantedCrimes, wantedBounty FROM wanted WHERE active='1' AND wantedID='%1'",_uid],2] call HC_fnc_asyncCall;
if (count _queryResult isEqualTo 0) exitWith {};

private _crimes = [_queryResult select 0] call HC_fnc_mresToArray;
if (_crimes isEqualType "") then {_crimes = call compile format ["%1",_crimes];};
private _index = _crimes find _code;
if (_index isEqualTo -1) exitWith {};
_crimes deleteAt _index;

//Take that crime's bounty off (never below 0)
private _crimesConfig = getArray (missionConfigFile >> "Life_Settings" >> "crimes");
private _cfgIndex = _crimesConfig findIf {(_x select 2) isEqualTo _code};
private _price = if (_cfgIndex isEqualTo -1) then {0} else {parseNumber ((_crimesConfig select _cfgIndex) select 1)};
private _bounty = ((_queryResult select 1) - _price) max 0;

private _query = if (_crimes isEqualTo []) then {
    format ["UPDATE wanted SET active = '0', wantedCrimes = '[]', wantedBounty = 0 WHERE wantedID='%1'",_uid]
} else {
    format ["UPDATE wanted SET wantedCrimes = '%1', wantedBounty = '%2' WHERE wantedID='%3'",[_crimes] call HC_fnc_mresArray,[_bounty] call HC_fnc_numberSafe,_uid]
};
[_query,1] call HC_fnc_asyncCall;
