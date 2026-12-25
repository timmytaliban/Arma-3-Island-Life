/*
    File: fn_evidenceMenu.sqf

    Description:
    The Evidence Bag menu (dialog\evidence.hpp, Config_Evidence.hpp), police only.
    Lists what can be seized (fn_evidenceSources.sqf) with a tick box each. Virtual
    items also have an amount box (starts at all of them). Gear is one row per kind
    of item: ticking it takes all of them. What's inside a uniform, vest or backpack
    is listed under it, indented, and can be seized on its own; seizing the uniform,
    vest or backpack takes everything in it too. Seize sends the ticked rows to the server
    (TON_fnc_evidenceSeize), which moves them to the Evidence Vault and answers with
    fn_evidenceResult.sqf. Cash on the ground is listed with the virtual items (class
    "money"); seizing it removes it, it doesn't go to the vault.

    PARAMETERS:
        0: STRING - "open"  (1: OBJECT what the player is looking at; must be spawned)
                    "tab"   (1: "v" vItems, "g" Gear)
                    "draw"  List it again
                    "seize" Seize what's ticked
*/
#define IDD 3900
#define RSERV 2

disableSerialization;
params [["_mode","",[""]],["_arg",objNull]];
private _display = findDisplay IDD;

switch (_mode) do {
    case "open": {
        waitUntil {!dialog};
        if (!alive player || {!createDialog "life_evidence_menu"}) exitWith {};
        life_evi_target = _arg;
        life_evi_tab = "v";
        life_evi_pending = -10;
        ["draw"] call life_fnc_evidenceMenu;

        //Close it when the player can't use it any more
        while {!isNull (findDisplay IDD)} do {
            if (!alive player || {!(isNull objectParent player)} || {life_isknocked} || {life_istazed} || {player getVariable ["restrained",false]}) exitWith {(findDisplay IDD) closeDisplay 2;};
            uiSleep 0.5;
        };
    };

    case "tab": {
        if (isNull _display) exitWith {};
        life_evi_tab = _arg;
        ["draw"] call life_fnc_evidenceMenu;
    };

    case "draw": {
        if (isNull _display) exitWith {};
        private _group = _display displayCtrl 3904;
        {ctrlDelete _x;} forEach (_display getVariable ["controls",[]]);
        private _controls = [];
        private _rows = []; //[tick box, amount box (controlNull for gear), kind, class, how many there are, class of what it's inside ("" = nothing)]

        //The open tab is brighter
        {
            _x params ["_idc","_tab"];
            private _alpha = [0.3,0.9] select (_tab isEqualTo life_evi_tab);
            (_display displayCtrl _idc) ctrlSetBackgroundColor [
                profileNamespace getVariable ["GUI_BCG_RGB_R",0.3843],profileNamespace getVariable ["GUI_BCG_RGB_G",0.7019],profileNamespace getVariable ["GUI_BCG_RGB_B",0.8862],_alpha];
        } forEach [[3901,"v"],[3902,"g"]];

        ([player,life_evi_tab,life_evi_target] call life_fnc_evidenceSources) params ["_kind","_sources","_why"];
        private _name = if (_kind isEqualTo "ground") then {
            format [localize "STR_Evi_Ground",getNumber (missionConfigFile >> "Evidence" >> "radius")]
        } else {
            private _placeable = life_evi_target getVariable ["life_placeable",[]];
            private _n = if (_placeable isEqualTo []) then {
                getText (configFile >> "CfgVehicles" >> (typeOf life_evi_target) >> "displayName")
            } else {
                getText (missionConfigFile >> "Placeables" >> "Objects" >> (_placeable select 1) >> "displayName")
            };
            if (isLocalized _n) then {localize _n} else {_n}
        };
        (_display displayCtrl 3903) ctrlSetText format [localize "STR_Evi_From",_name];

        //What's there: [sort key, name, amount, icon, kind, class, inside]. Kinds: "v" virtual item, 0 weapon, 1 magazine, 2 item, 3 backpack
        //The sort key of something inside a container starts with the container's, so it's listed right under it
        private _items = [];
        private _fnc_add = {
            params ["_k","_class","_n",["_in",""],["_inKey",""]];
            private _i = _items findIf {(_x select 4) isEqualTo _k && {(_x select 5) == _class} && {(_x select 6) == _in}};
            if (_i > -1) exitWith {
                (_items select _i) set [2,((_items select _i) select 2) + _n];
                (_items select _i) select 0
            };
            private _cfg = if (_k isEqualTo "v") then {missionConfigFile >> "VirtualItems" >> _class} else {
                private _c = configFile >> (["CfgWeapons","CfgMagazines","CfgWeapons","CfgVehicles"] select _k) >> _class;
                if (isClass _c) then {_c} else {configFile >> "CfgGlasses" >> _class}
            };
            private _isCash = _k isEqualTo "v" && {_class isEqualTo "money"}; //Not a virtual item: no config
            private _label = if (_isCash) then {"STR_Admin_EspCash"} else {getText (_cfg >> "displayName")};
            if (isLocalized _label) then {_label = localize _label;};
            if (_label isEqualTo "") then {_label = _class;};
            private _key = format ["%1%2|%3|",_inKey,toLower _label,toLower _class];
            private _icon = if (_isCash) then {"icons\ico_money.paa"} else {getText (_cfg >> (["picture","icon"] select (_k isEqualTo "v")))};
            _items pushBack [_key,_label,_n,_icon,_k,_class,_in];
            _key
        };
        //Everything in a container, and in the uniforms / vests / backpacks in it
        private _fnc_addGear = {
            params ["_from",["_in",""],["_inKey",""]];
            {
                private _k = _forEachIndex;
                {[_k,_x,1,_in,_inKey] call _fnc_add;} forEach _x;
            } forEach [weaponCargo _from,magazineCargo _from,itemCargo _from,backpackCargo _from];
            {
                _x params ["_class","_obj"];
                private _k = [2,3] select ((getNumber (configFile >> "CfgVehicles" >> _class >> "isBackpack")) isEqualTo 1);
                private _key = [_k,_class,0,_in,_inKey] call _fnc_add; //Already listed: only its key
                [_obj,_class,_key] call _fnc_addGear;
            } forEach (everyContainer _from);
        };
        if (_why isEqualTo "") then {
            {
                private _source = _x;
                if (life_evi_tab isEqualTo "v") then {
                    private _list = if (_kind isEqualTo "ground") then {[_source getVariable ["item",[]]]} else {(_source getVariable ["Trunk",[[],0]]) param [0,[]]};
                    {
                        _x params [["_class",""],["_qty",0]];
                        if (_qty > 0 && {(_kind isEqualTo "ground" && {_class isEqualTo "money"}) || {isClass (missionConfigFile >> "VirtualItems" >> _class)}}) then {["v",_class,_qty] call _fnc_add;};
                    } forEach _list;
                } else {
                    [_source] call _fnc_addGear;
                };
            } forEach _sources;
        };
        _items = _items select {(_x select 2) > 0};
        _items sort true;

        private _fnc_ctrl = {
            params ["_class","_pos"];
            private _c = _display ctrlCreate [_class,-1,_group];
            _c ctrlSetPosition _pos;
            _c ctrlCommit 0;
            _controls pushBack _c;
            _c
        };
        if (_items isEqualTo []) then {
            private _c = ["Life_EvidenceText",[0.005,0.005,0.41,0.04]] call _fnc_ctrl;
            _c ctrlSetText localize ([_why,"STR_Evi_Nothing"] select (_why isEqualTo ""));
        };
        {
            _x params ["","_label","_qty","_icon","_k","_class","_in"];
            private _x0 = [0.03,0] select (_in isEqualTo ""); //Inside something: indented
            private _y = 0.005 + (_forEachIndex * 0.045);
            private _tick = ["Life_EvidenceTick",[0.005 + _x0,_y,0.03,0.04]] call _fnc_ctrl;
            private _pic = ["Life_EvidenceIcon",[0.04 + _x0,_y,0.035,0.04]] call _fnc_ctrl;
            _pic ctrlSetText _icon;
            private _isV = _k isEqualTo "v";
            private _text = ["Life_EvidenceText",[0.08 + _x0,_y,([0.33,0.25] select _isV) - _x0,0.04]] call _fnc_ctrl;
            _text ctrlSetText (if (_isV && {_class isEqualTo "money"}) then {format ["$%1 %2",[_qty] call life_fnc_numberText,_label]} else {format ["%1x %2",_qty,_label]});
            _text ctrlSetTooltip _label;
            private _edit = controlNull;
            if (_isV) then {
                _edit = ["Life_EvidenceAmount",[0.335,_y + 0.003,0.075,0.034]] call _fnc_ctrl;
                _edit ctrlSetText (_qty toFixed 0);
                _edit ctrlSetTooltip localize "STR_Evi_Amount_Tip";
            };
            _rows pushBack [_tick,_edit,_k,_class,_qty,_in];
        } forEach _items;

        _display setVariable ["controls",_controls];
        _display setVariable ["rows",_rows];
        //Where these rows came from (objNull = the ground), sent along with them
        _display setVariable ["target",[objNull,life_evi_target] select (_kind isEqualTo "target")];
    };

    case "seize": {
        if (isNull _display) exitWith {};
        if ((diag_tickTime - life_evi_pending) < 5) exitWith {hint localize "STR_NOTF_ActionDelay";};
        if ((missionNamespace getVariable ["life_inv_evidenceBag",0]) < 1) exitWith {hint localize "STR_Evi_NoBag";};

        private _ticked = (_display getVariable ["rows",[]]) select {cbChecked (_x select 0)};
        if (_ticked isEqualTo []) exitWith {hint localize "STR_Global_NoSelection";};
        private _bad = false;
        private _picks = _ticked apply {
            _x params ["","_edit","_k","_class","_qty","_in"];
            if (_k isEqualTo "v") then {
                private _text = ctrlText _edit;
                private _n = if ([_text] call TON_fnc_isnumber) then {floor (parseNumber _text)} else {0};
                if (_n < 1) then {_bad = true;};
                _qty = _n min _qty; //More than there is: all of it
            };
            [_k,_class,_qty,_in]
        };
        if (_bad) exitWith {hint localize "STR_MISC_WrongNumFormat";};

        life_evi_pending = diag_tickTime;
        [player,life_evi_tab,_display getVariable ["target",objNull],_picks] remoteExecCall ["TON_fnc_evidenceSeize",RSERV];
    };
};
