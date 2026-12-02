/*
    File: fn_adminGearClasses.sqf

    Description:
    A player's Arma gear, grouped for the admin menus' player info
    (fn_adminInvText.sqf shows it under "Player Inventory"), in this order:
        Hat, Glasses, Uniform, Uniform Storage, Vest, Vest Storage,
        Backpack, Backpack Storage, Weapons (each weapon, then its attachments
        and loaded magazine), Other Items (map, GPS, radio, compass, watch, NVGs...)

    PARAMETERS:
        0: OBJECT - A player: what they have on them now
           or ARRAY - Their saved gear for a side (the database's <side>_gear, as saved by
                      fn_saveGear.sqf: [uniform, vest, backpack, goggles, headgear, assigned items,
                      primary, handgun, uniform items, uniform mags, backpack items, backpack mags,
                      vest items, vest mags, primary attachments, handgun attachments, virtual items])

    RETURNS:
        ARRAY - [[group title STR_ key, [class names]], ...] in the order above ("" left out)
*/
params [["_source",[],[objNull,[]]]];

private _groups = [];
if (_source isEqualType objNull) then {
    if (isNull _source) exitWith {};
    private _u = _source;
    _groups = [
        ["STR_Admin_InvHat",            [headgear _u]],
        ["STR_Admin_InvGlasses",        [goggles _u]],
        ["STR_Admin_InvUniform",        [uniform _u]],
        ["STR_Admin_InvUniformStorage", uniformItems _u],
        ["STR_Admin_InvVest",           [vest _u]],
        ["STR_Admin_InvVestStorage",    vestItems _u],
        ["STR_Admin_InvBackpack",       [backpack _u]],
        ["STR_Admin_InvBackpackStorage", backpackItems _u],
        ["STR_Admin_InvWeapons",
            [primaryWeapon _u] + (primaryWeaponItems _u) + (primaryWeaponMagazine _u)
            + [handgunWeapon _u] + (handgunItems _u) + (handgunMagazine _u)
            + [secondaryWeapon _u] + (secondaryWeaponItems _u) + (secondaryWeaponMagazine _u)],
        ["STR_Admin_InvOther",          assignedItems _u]
    ];
} else {
    _source params [["_uni",""],["_vest",""],["_bag",""],["_goggles",""],["_head",""],["_assigned",[]],["_prim",""],["_hand",""],
        ["_uItems",[]],["_uMags",[]],["_bItems",[]],["_bMags",[]],["_vItems",[]],["_vMags",[]],["_pItems",[]],["_hItems",[]]];
    _groups = [
        ["STR_Admin_InvHat",            [_head]],
        ["STR_Admin_InvGlasses",        [_goggles]],
        ["STR_Admin_InvUniform",        [_uni]],
        ["STR_Admin_InvUniformStorage", _uItems + _uMags],
        ["STR_Admin_InvVest",           [_vest]],
        ["STR_Admin_InvVestStorage",    _vItems + _vMags],
        ["STR_Admin_InvBackpack",       [_bag]],
        ["STR_Admin_InvBackpackStorage", _bItems + _bMags],
        ["STR_Admin_InvWeapons",        [_prim] + _pItems + [_hand] + _hItems],
        ["STR_Admin_InvOther",          _assigned]
    ];
};

_groups apply {[_x select 0,(_x select 1) select {_x isEqualType "" && {!(_x isEqualTo "")}}]}
