#include "..\..\script_macros.hpp"
/*
    File: fn_adminSelfToggle.sqf

    Description:
    Admin menu toggles that only affect the admin using them (like God Mode).
    Running one again turns it off. They all switch off when you respawn
    (fn_onPlayerRespawn.sqf), since they're attached to your old body.

    PARAMETERS:
        0: STRING - "ammo"    Infinite Ammo: your magazine refills every time you fire
                    "recoil"  No Recoil: no recoil and no weapon sway
                    "stamina" No Stamina: no fatigue or stamina drain
*/
#define MIN_ADMIN_LEVEL 4

params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

switch (_mode) do {
    case "ammo": {
        life_admin_infAmmo = !life_admin_infAmmo;
        if (life_admin_infAmmo) then {
            life_admin_infAmmoEH = player addEventHandler ["Fired",{
                params ["_unit","_weapon"];
                _unit setAmmo [_weapon,1e6]; //Capped to the magazine size, i.e. a full magazine
            }];
        } else {
            if (life_admin_infAmmoEH > -1) then {player removeEventHandler ["Fired",life_admin_infAmmoEH];};
            life_admin_infAmmoEH = -1;
        };
        titleText [localize (["STR_ANOTF_InfAmmoOff","STR_ANOTF_InfAmmoOn"] select life_admin_infAmmo),"PLAIN"]; titleFadeOut 2;
    };

    case "recoil": {
        life_admin_noRecoil = !life_admin_noRecoil;
        player setUnitRecoilCoefficient ([1,0] select life_admin_noRecoil);
        player setCustomAimCoef ([life_buff_sway,0] select life_admin_noRecoil); //0 = no weapon sway (off: back to any buff sway, Config_Buffs.hpp)
        titleText [localize (["STR_ANOTF_NoRecoilOff","STR_ANOTF_NoRecoilOn"] select life_admin_noRecoil),"PLAIN"]; titleFadeOut 2;
    };

    case "stamina": {
        life_admin_noStamina = !life_admin_noStamina;
        //When turned off, go back to the server setting (Config_Master.hpp enable_fatigue)
        private _normal = LIFE_SETTINGS(getNumber,"enable_fatigue") isEqualTo 1;
        private _on = !life_admin_noStamina && _normal;
        player enableFatigue _on;
        player enableStamina _on;
        if (life_admin_noStamina) then {player setFatigue 0; player setStamina 1e6;};
        titleText [localize (["STR_ANOTF_NoStaminaOff","STR_ANOTF_NoStaminaOn"] select life_admin_noStamina),"PLAIN"]; titleFadeOut 2;
    };
};
