/*
    File: fn_evidenceStore.sqf

    Description:
    Evidence Vault (Config_Evidence.hpp): puts virtual items the police seized with
    the interaction key in the vault. Sent by the officer who seized them, after they
    were taken: an illegal item on the ground (fn_pickupItem.sqf), or by searching a
    vehicle (fn_vehInvSearch.sqf), storage (fn_containerInvSearch.sqf) or person
    (fn_copSearch.sqf). Evidence Bags use fn_evidenceSeize.sqf instead.
    If someone has the vault open, it waits until they close it. These always go in,
    even if the vault is full (they're already gone from where they were).

    PARAMETERS:
        0: OBJECT - The police officer
        1: ARRAY  - [[virtual item, amount], ...]
*/
params [["_unit",objNull,[objNull]],["_items",[],[[]]]];
if (isNull _unit || {!isPlayer _unit} || {!((side (group _unit)) isEqualTo west)}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _vault = missionNamespace getVariable ["evidencebox",objNull];
if (isNull _vault) exitWith {};

_items = _items select {
    _x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType ""} && {(_x select 1) isEqualType 0} && {(_x select 1) >= 1}
        && {isClass (missionConfigFile >> "VirtualItems" >> (_x select 0))}
};
if (_items isEqualTo []) exitWith {};
[_unit,"evidence","",_items apply {[_x select 0,floor (_x select 1)]}] call TON_fnc_policeLogWrite;

[_vault,_items] spawn {
    params ["_vault","_items"];
    private _done = false;
    while {!_done && {!isNull _vault}} do {
        //Check and change in one go
        isNil {
            private _by = _vault getVariable ["trunk_in_use_by",objNull];
            private _busy = (_vault getVariable ["trunk_in_use",false]) && {!isNull _by} && {alive _by} && {(_by distance _vault) < 10};
            if (!_busy) then {
                private _inv = (_vault getVariable ["Trunk",[[],0]]) param [0,[]];
                {_inv = [_inv,_x select 0,floor (_x select 1)] call life_fnc_craftList;} forEach _items;
                _vault setVariable ["Trunk",[_inv,[_inv] call life_fnc_craftWeight],true];
                _done = true;
            };
        };
        if (!_done) then {uiSleep 1;};
    };
};
