#include "..\..\script_macros.hpp"
/*
    File: fn_adminSelfToggle.sqf

    Description:
    Admin menu toggles that only affect the admin using them (like God Mode).
    Running one again turns it off. They all switch off when you respawn
    (fn_onPlayerRespawn.sqf), since they're attached to your old body.

    PARAMETERS:
        0: STRING - "ammo"    Infinite Ammo: your magazine refills every time you fire, with no reloading
                              (single-shot launchers / grenade launchers and bolt actions included)
                    "recoil"  No Recoil: no recoil and no weapon sway
                    "stamina" No Stamina: no fatigue or stamina drain
*/
#define MIN_ADMIN_LEVEL 3

params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

switch (_mode) do {
    case "ammo": {
        life_admin_infAmmo = !life_admin_infAmmo;
        if (life_admin_infAmmo) then {
            life_admin_infAmmoEH = player addEventHandler ["Fired",{
                params ["_unit","_weapon","_muzzle","","","_magazine"];
                //Refill the muzzle that fired (so a rifle's grenade launcher refills too); capped to the magazine size
                _unit setAmmo [_muzzle,1e6];
                //Full auto / burst weapons keep their normal fire rate. Others: no wait between shots
                //(bolt actions, launchers, grenade launchers). Worked out once per weapon + muzzle.
                if (isNil "life_admin_infAmmoAuto") then {life_admin_infAmmoAuto = createHashMap;};
                private _key = _weapon + "|" + _muzzle;
                private _auto = life_admin_infAmmoAuto get _key;
                if (isNil "_auto") then {
                    private _cfg = configFile >> "CfgWeapons" >> _weapon;
                    if !(_muzzle isEqualTo _weapon) then {_cfg = _cfg >> _muzzle;};
                    _auto = (getArray (_cfg >> "modes")) findIf {
                        private _mode = if (_x isEqualTo "this") then {_cfg} else {_cfg >> _x};
                        (getNumber (_mode >> "autoFire")) isEqualTo 1 || {(getNumber (_mode >> "burst")) > 1}
                    } > -1;
                    life_admin_infAmmoAuto set [_key,_auto];
                };
                if (_auto) exitWith {}; //Full magazine every shot is enough for these
                _unit setWeaponReloadingTime [_unit,_muzzle,0];

                //Single-shot magazines (launchers, 1-round grenades): the engine may still start a reload / unload
                //the empty magazine. Next frame: if it did, put a full magazine straight back in, no reload
                [_unit,_weapon,_muzzle,_magazine] spawn {
                    params ["_unit","_weapon","_muzzle","_magazine"];
                    uiSleep 0.01;
                    if (!life_admin_infAmmo || {!alive _unit}) exitWith {};
                    if ((_unit ammo _muzzle) < 1 && {_weapon in (weapons _unit)}) then {
                        _unit addWeaponItem [_weapon,[_magazine,getNumber (configFile >> "CfgMagazines" >> _magazine >> "count"),_muzzle],true]; //true = loaded instantly
                    };
                    _unit setAmmo [_muzzle,1e6];
                    _unit setWeaponReloadingTime [_unit,_muzzle,0];
                };
            }];
        } else {
            if (life_admin_infAmmoEH > -1) then {player removeEventHandler ["Fired",life_admin_infAmmoEH];};
            life_admin_infAmmoEH = -1;
        };
        ["STR_Admin_InfAmmo",life_admin_infAmmo] call life_fnc_adminToggleMsg;
    };

    case "recoil": {
        life_admin_noRecoil = !life_admin_noRecoil;
        player setUnitRecoilCoefficient ([1,0] select life_admin_noRecoil);
        player setCustomAimCoef ([life_buff_sway,0] select life_admin_noRecoil); //0 = no weapon sway (off: back to any buff sway, Config_Buffs.hpp)
        ["STR_Admin_NoRecoil",life_admin_noRecoil] call life_fnc_adminToggleMsg;
    };

    case "stamina": {
        life_admin_noStamina = !life_admin_noStamina;
        //When turned off, go back to the server setting (Config_Master.hpp enable_fatigue)
        private _normal = LIFE_SETTINGS(getNumber,"enable_fatigue") isEqualTo 1;
        private _on = !life_admin_noStamina && _normal;
        player enableFatigue _on;
        player enableStamina _on;
        if (life_admin_noStamina) then {player setFatigue 0; player setStamina 1e6;};
        ["STR_Admin_NoStamina",life_admin_noStamina] call life_fnc_adminToggleMsg;
    };
};
