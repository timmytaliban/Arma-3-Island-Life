#include "..\..\script_macros.hpp"
/*
    File: fn_cpBuilder.sqf

    Description:
    Police Checkpoint Builder (Police Menu > Checkpoint Builder). A Zeus-like
    free camera: pick an item on the left, a preview follows the mouse, click
    to place it. Placing / removing is done by the server (TON_fnc_checkpointPlace /
    TON_fnc_checkpointRemove), so everyone sees the items; the price comes out of
    the bank once it's placed (life_fnc_cpResult). Settings: config\Config_Checkpoints.hpp.

    Controls:
        Left click            Place the item (not on the panel)
        Right mouse (hold)    Pan the camera
        W A S D               Move the camera (Shift: faster)
        Q / E                 Raise / lower the camera
        Arrow Up / Down       Raise / lower the item
        Arrow Left / Right    Rotate the item
        G                     Snapping on / off (on: sits on the ground, follows the slope;
                              off: stays upright at the height you set)
        Delete                Remove the checkpoint item under the mouse (no refund)
        Esc                   Exit

    Limits: the camera stays within cameraRange of the officer and no more than
    cameraMaxHeight above them; items within placeRange. Nothing can be placed in a
    building exclusion zone, and the camera can't go into one.
    The preview is never put where it would touch a person (it would push them),
    and nothing can be placed there (the server checks too).
    The screen blurs as the camera nears the edge of its range (BLUR_START / BLUR_MAX).
    While the builder is open, no other units are drawn (no spying with the camera).
    It closes by itself if the officer dies, is restrained, tazed or knocked out.

    PARAMETERS:
        0: STRING - "open" (spawned), "close", "select", "snap", "frame", "draw",
                    "key", "keyup", "mousedown", "mouseup", "mousemove"
        1: ARRAY  - Event handler arguments
*/
#define IDD 9600
#define IDC_LIST 9601
#define IDC_INFO 9602
#define IDC_SNAP 9604
//Panel area (checkpoint_builder.hpp): clicks here don't place items
#define CPB_PANEL [0.01,0.2,0.18,0.85]
#define CAM_SPEED 6
#define CAM_SPEED_FAST 15
#define CAM_VSPEED 4
#define CAM_SENS 0.04
#define ROT_SPEED 90
#define LIFT_SPEED 1.5
#define MAX_LIFT 5
//Screen blur near the edge of the camera's range: from 80% of the way out, strongest (BLUR_MAX) at the limit
#define BLUR_START 0.8
#define BLUR_MAX 5
//Keys: W A S D, Q E, arrows, Shift
#define KEY_W 17
#define KEY_A 30
#define KEY_S 31
#define KEY_D 32
#define KEY_Q 16
#define KEY_E 18
#define KEY_UP 200
#define KEY_DOWN 208
#define KEY_LEFT 203
#define KEY_RIGHT 205
#define KEY_G 34
#define KEY_DEL 211

disableSerialization;
params [["_mode","",[""]],["_args",[],[[]]]];
private _cfg = missionConfigFile >> "Checkpoints";

//My placed items
private _fnc_mine = {
    private _uid = getPlayerUID player;
    (missionNamespace getVariable ["life_cp_objects",[]]) select {!isNull _x && {((_x getVariable ["life_cp",[""]]) select 0) isEqualTo _uid}}
};

//Would the item (bounding box _bb, at _pos ASL, facing _dir with _up) touch a living person?
//(TON_fnc_checkpointPlace checks the same way.) _pos is where it stands, so its height goes up from there.
private _fnc_touchesUnit = {
    params ["_bb","_pos","_dir","_up"];
    if (_bb isEqualTo []) exitWith {false};
    _bb params ["_min","_max","_radius"];
    private _side = _dir vectorCrossProduct _up;
    private _height = (_max select 2) - (_min select 2);
    (allUnits findIf {
        alive _x && {(_x distance2D (ASLToAGL _pos)) < (_radius + 1.5)} && {
            private _rel = (getPosASL _x) vectorDiff _pos;
            private _lx = _rel vectorDotProduct _side;
            private _ly = _rel vectorDotProduct _dir;
            private _lz = _rel vectorDotProduct _up;
            _lx > ((_min select 0) - 0.4) && {_lx < ((_max select 0) + 0.4)}
            && {_ly > ((_min select 1) - 0.4)} && {_ly < ((_max select 1) + 0.4)}
            && {_lz > -1.9} && {_lz < (_height + 0.1)}
        }
    }) > -1
};

//Keys: return true for the ones the builder uses (handled before the switch so the value is returned)
//(Also added to the item list, so it doesn't use the arrows / letters itself: a key can arrive
//twice, so G and Delete only act when the key goes down, not again while it's held)
if (_mode isEqualTo "key") exitWith {
    _args params ["","_key"];
    if (_key isEqualTo 1) exitWith {false}; //Esc: closes the builder
    if !(_key in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_Q,KEY_E,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_G,KEY_DEL,42,54]) exitWith {false};
    private _fresh = !(_key in life_cp_keys);
    life_cp_keys pushBackUnique _key;
    if (_fresh) then {
        if (_key isEqualTo KEY_G) then {["snap"] call life_fnc_cpBuilder;};
        //Delete: the checkpoint item under the mouse
        if (_key isEqualTo KEY_DEL && {!isNull life_cp_hover} && {!life_cp_pending}) then {
            [player,"object",life_cp_hover] remoteExec ["TON_fnc_checkpointRemove",RSERV];
        };
    };
    true
};
if (_mode isEqualTo "keyup") exitWith {
    _args params ["","_key"];
    life_cp_keys = life_cp_keys - [_key];
    false
};

switch (_mode) do {
    case "open": {
        if (missionNamespace getVariable ["life_cp_active",false]) exitWith {};
        if !(playerSide isEqualTo west) exitWith {};
        if (FETCH_CONST(life_coplevel) < getNumber (_cfg >> "copLevel")) exitWith {hint localize "STR_CP_NoRank";};
        if (!alive player || {player getVariable ["restrained",false]} || {life_istazed} || {life_isknocked} || {!isNull objectParent player}) exitWith {hint localize "STR_CP_CantNow";};
        if !(([getPosASL player] call life_fnc_cpInZone) isEqualTo "") exitWith {hint localize "STR_CP_InZone";};

        closeDialog 0; //The Police Menu
        uiSleep 0.05;
        if !(createDialog "Life_CheckpointBuilder") exitWith {};
        private _display = findDisplay IDD;
        if (isNull _display) exitWith {};

        life_cp_active = true;
        life_cp_keys = [];
        life_cp_rmb = false;
        life_cp_pending = false;
        life_cp_snap = missionNamespace getVariable ["life_cp_snap",true];
        life_cp_objDir = getDir player;
        life_cp_lift = 0;
        life_cp_item = "";
        life_cp_bb = [];
        life_cp_ghost = objNull;
        life_cp_hover = objNull;
        life_cp_place = [];
        life_cp_status = "";
        life_cp_hidden = [];
        life_cp_nextUI = 0;
        //Edge-of-range blur (frame)
        life_cp_blur = ppEffectCreate ["DynamicBlur",470];
        life_cp_blurNow = 0;

        //Camera: behind and above the officer, looking where they look
        life_cp_yaw = getDir player;
        life_cp_pitch = -30;
        life_cp_alt = 6 min (getNumber (_cfg >> "cameraMaxHeight")); //Starting height (no higher than the limit)
        life_cp_cam = "camera" camCreate (player modelToWorld [0,-6,6]);
        life_cp_cam cameraEffect ["internal","back"];
        showCinemaBorder false;
        life_cp_cam setPosASL (AGLToASL (player modelToWorld [0,-6,6]));

        //Items (an item whose class doesn't exist is left out)
        private _list = _display displayCtrl IDC_LIST;
        lbClear _list;
        {
            private _class = getText (_x >> "className");
            if (isClass (configFile >> "CfgVehicles" >> _class)) then {
                private _name = getText (_x >> "displayName");
                if (isLocalized _name) then {_name = localize _name;};
                private _index = _list lbAdd format ["%1 - $%2",_name,[getNumber (_x >> "price")] call life_fnc_numberText];
                _list lbSetData [_index,configName _x];
            };
        } forEach ("true" configClasses (_cfg >> "Items"));

        //Input
        _display displayAddEventHandler ["KeyDown","[""key"",_this] call life_fnc_cpBuilder"];
        _display displayAddEventHandler ["KeyUp","[""keyup"",_this] call life_fnc_cpBuilder"];
        //The list keeps focus after you click it: stop it using the builder's keys (arrows would change the item)
        _list ctrlAddEventHandler ["KeyDown","[""key"",_this] call life_fnc_cpBuilder"];
        _list ctrlAddEventHandler ["KeyUp","[""keyup"",_this] call life_fnc_cpBuilder"];
        _display displayAddEventHandler ["MouseButtonDown","[""mousedown"",_this] call life_fnc_cpBuilder"];
        _display displayAddEventHandler ["MouseButtonUp","[""mouseup"",_this] call life_fnc_cpBuilder"];
        _display displayAddEventHandler ["MouseMoving","[""mousemove"",_this] call life_fnc_cpBuilder"];
        life_cp_frameEH = addMissionEventHandler ["EachFrame",{["frame"] call life_fnc_cpBuilder;}];
        life_cp_drawEH = addMissionEventHandler ["Draw3D",{["draw"] call life_fnc_cpBuilder;}];

        if (lbSize _list > 0) then {_list lbSetCurSel 0;};
        ["snaptext"] call life_fnc_cpBuilder;
    };

    case "close": {
        if !(missionNamespace getVariable ["life_cp_active",false]) exitWith {};
        life_cp_active = false;
        if (!isNil "life_cp_frameEH") then {removeMissionEventHandler ["EachFrame",life_cp_frameEH]; life_cp_frameEH = nil;};
        if (!isNil "life_cp_drawEH") then {removeMissionEventHandler ["Draw3D",life_cp_drawEH]; life_cp_drawEH = nil;};
        if !(isNull life_cp_ghost) then {deleteVehicle life_cp_ghost;};
        life_cp_ghost = objNull;
        if !(isNull life_cp_cam) then {
            life_cp_cam cameraEffect ["terminate","back"];
            camDestroy life_cp_cam;
        };
        if (!isNil "life_cp_blur") then {
            life_cp_blur ppEffectEnable false;
            ppEffectDestroy life_cp_blur;
            life_cp_blur = nil;
        };
        //Show the units again (only the ones the builder hid)
        {if !(isNull _x) then {_x hideObject false;};} forEach life_cp_hidden;
        life_cp_hidden = [];
        if !(isNull (findDisplay IDD)) then {closeDialog 0;};
    };

    //Item picked in the list: new preview (only on this computer)
    case "select": {
        private _display = findDisplay IDD;
        if (isNull _display) exitWith {};
        private _list = _display displayCtrl IDC_LIST;
        if (lbCurSel _list < 0) exitWith {};
        life_cp_item = _list lbData (lbCurSel _list);
        if !(isNull life_cp_ghost) then {deleteVehicle life_cp_ghost;};
        private _class = getText (_cfg >> "Items" >> life_cp_item >> "className");
        //Local simple object: only this officer sees it, and it has no physics, so it can't push anyone.
        //The real item is only created (for everyone) by the server when it's placed.
        life_cp_ghost = createSimpleObject [_class,[0,0,0],true];
        life_cp_bb = boundingBoxReal life_cp_ghost; //For the "touches someone" check
        life_cp_ghost hideObject true; //Shown once it has a spot (frame)
        life_cp_ghost setPosASL [0,0,-500];
        ctrlSetFocus (_display displayCtrl IDC_INFO); //So W / S etc. don't move the list
    };

    case "snap": {
        life_cp_snap = !life_cp_snap;
        ["snaptext"] call life_fnc_cpBuilder;
    };

    case "snaptext": {
        private _display = findDisplay IDD;
        if (isNull _display) exitWith {};
        private _btn = _display displayCtrl IDC_SNAP;
        _btn ctrlSetText localize "STR_CP_Snap"; //Green: on, grey: off
        _btn ctrlSetBackgroundColor ([[0.2,0.2,0.2,0.8],[0.15,0.55,0.2,0.8]] select life_cp_snap);
    };

    case "mousedown": {
        _args params ["","_button","_mx","_my"];
        if (_button isEqualTo 1) exitWith {life_cp_rmb = true;};
        if !(_button isEqualTo 0) exitWith {};
        //Not on the panel
        CPB_PANEL params ["_px1","_py1","_px2","_py2"];
        if (_mx >= (_px1 * safezoneW + safezoneX) && {_mx <= (_px2 * safezoneW + safezoneX)} && {_my >= (_py1 * safezoneH + safezoneY)} && {_my <= (_py2 * safezoneH + safezoneY)}) exitWith {};
        if (life_cp_pending || {!(life_cp_status isEqualTo "")} || {life_cp_place isEqualTo []}) exitWith {};

        life_cp_pending = true;
        life_cp_place params ["_pos","_dir","_up"];
        [player,life_cp_item,_pos,_dir,_up] remoteExec ["TON_fnc_checkpointPlace",RSERV];
        //No answer: let them try again
        [] spawn {uiSleep 5; life_cp_pending = false;};
    };

    case "mouseup": {
        _args params ["","_button"];
        if (_button isEqualTo 1) then {life_cp_rmb = false;};
    };

    case "mousemove": {
        _args params ["","_dx","_dy"];
        if (!life_cp_rmb) exitWith {};
        life_cp_yaw = (life_cp_yaw + (_dx * CAM_SENS * 100)) mod 360;
        life_cp_pitch = ((life_cp_pitch - (_dy * CAM_SENS * 100)) max -89) min 60;
    };

    case "frame": {
        if (!life_cp_active) exitWith {};
        if (isNull (findDisplay IDD) || {!alive player} || {player getVariable ["restrained",false]} || {life_istazed} || {life_isknocked}) exitWith {["close"] call life_fnc_cpBuilder;};
        private _dt = diag_deltaTime min 0.1;

        //--- Camera
        private _fwd = [sin life_cp_yaw, cos life_cp_yaw, 0];
        private _right = [cos life_cp_yaw, -(sin life_cp_yaw), 0];
        private _move = [0,0,0];
        if (KEY_W in life_cp_keys) then {_move = _move vectorAdd _fwd;};
        if (KEY_S in life_cp_keys) then {_move = _move vectorDiff _fwd;};
        if (KEY_D in life_cp_keys) then {_move = _move vectorAdd _right;};
        if (KEY_A in life_cp_keys) then {_move = _move vectorDiff _right;};
        //Q / E: camera up / down
        if (KEY_Q in life_cp_keys) then {life_cp_alt = life_cp_alt + CAM_VSPEED * _dt;};
        if (KEY_E in life_cp_keys) then {life_cp_alt = life_cp_alt - CAM_VSPEED * _dt;};
        life_cp_alt = (life_cp_alt max 1) min (getNumber (_cfg >> "cameraMaxHeight"));
        private _speed = [CAM_SPEED,CAM_SPEED_FAST] select ((42 in life_cp_keys) || (54 in life_cp_keys));
        private _old = getPosASL life_cp_cam;
        private _new = _old vectorAdd ((vectorNormalized _move) vectorMultiply (_speed * _dt));
        //Within cameraRange of the officer
        private _range = getNumber (_cfg >> "cameraRange");
        private _ppos = getPosASL player;
        private _flat = [(_new select 0) - (_ppos select 0),(_new select 1) - (_ppos select 1),0];
        if ((vectorMagnitude _flat) > _range) then {
            _flat = (vectorNormalized _flat) vectorMultiply _range;
            _new = [(_ppos select 0) + (_flat select 0),(_ppos select 1) + (_flat select 1),0];
        };
        //Not into an exclusion zone
        if !(([_new] call life_fnc_cpInZone) isEqualTo "") then {_new = _old;};
        //Height: life_cp_alt above the ground, but never more than cameraMaxHeight above the officer
        private _ground = (getTerrainHeightASL _new) max 0;
        _new set [2,((_ground + life_cp_alt) min ((_ppos select 2) + getNumber (_cfg >> "cameraMaxHeight"))) max (_ground + 1)];
        life_cp_cam setPosASL _new;

        //Blur near the edge of the range: starts BLUR_START of the way out, full at the limit
        //(distance from the officer, or height above them)
        private _maxH = getNumber (_cfg >> "cameraMaxHeight");
        private _edge = (((_new distance2D _ppos) / (_range max 1)) max (((_new select 2) - (_ppos select 2)) / (_maxH max 1)));
        private _blur = (((_edge - BLUR_START) / (1 - BLUR_START)) max 0 min 1) * BLUR_MAX;
        if (abs (_blur - life_cp_blurNow) > 0.02) then {
            life_cp_blurNow = _blur;
            life_cp_blur ppEffectEnable (_blur > 0);
            life_cp_blur ppEffectAdjust [_blur];
            life_cp_blur ppEffectCommit 0.1;
        };

        private _dir = [(sin life_cp_yaw) * (cos life_cp_pitch),(cos life_cp_yaw) * (cos life_cp_pitch),sin life_cp_pitch];
        life_cp_cam setVectorDirAndUp [_dir,_right vectorCrossProduct _dir];

        //--- Item rotation / height
        if (KEY_LEFT in life_cp_keys) then {life_cp_objDir = (life_cp_objDir - ROT_SPEED * _dt) mod 360;};
        if (KEY_RIGHT in life_cp_keys) then {life_cp_objDir = (life_cp_objDir + ROT_SPEED * _dt) mod 360;};
        if (KEY_UP in life_cp_keys) then {life_cp_lift = (life_cp_lift + LIFT_SPEED * _dt) min MAX_LIFT;};
        if (KEY_DOWN in life_cp_keys) then {life_cp_lift = (life_cp_lift - LIFT_SPEED * _dt) max 0;};

        //--- What's under the mouse
        private _camPos = getPosASL life_cp_cam;
        private _aim = AGLToASL (screenToWorld getMousePosition);
        private _ray = vectorNormalized (_aim vectorDiff _camPos);
        private _hits = lineIntersectsSurfaces [_camPos,_camPos vectorAdd (_ray vectorMultiply 300),life_cp_ghost,player,true,1,"VIEW","FIRE"];
        private _hitPos = _aim;
        life_cp_hover = objNull;
        if !(_hits isEqualTo []) then {
            (_hits select 0) params ["_p","","_obj","_parent"];
            _hitPos = _p;
            private _cps = missionNamespace getVariable ["life_cp_objects",[]];
            {if (!isNull _x && {_x in _cps}) exitWith {life_cp_hover = _x;};} forEach [_parent,_obj];
        };

        //--- Preview
        private _status = "";
        if (isNull life_cp_ghost) then {
            _status = "STR_CP_PickItem";
            life_cp_place = [];
        } else {
            private _up = if (life_cp_snap) then {surfaceNormal _hitPos} else {[0,0,1]};
            private _pos = +_hitPos;
            //Raised by the arrow keys: straight up, or along the slope's "up" when snapping
            _pos = _pos vectorAdd (_up vectorMultiply life_cp_lift);
            private _d0 = [sin life_cp_objDir, cos life_cp_objDir, 0];
            private _side = _d0 vectorCrossProduct _up;
            private _vdir = _up vectorCrossProduct _side;
            life_cp_place = [_pos,_vdir,_up];

            //Would it touch someone? Then don't move the preview there (it would push them)
            private _blocked = [life_cp_bb,_pos,_vdir,_up] call _fnc_touchesUnit;
            if (_blocked) then {
                life_cp_ghost hideObject true;
                life_cp_ghost setPosASL [0,0,-500];
            } else {
                life_cp_ghost hideObject false;
                life_cp_ghost setVectorDirAndUp [_vdir,_up];
                life_cp_ghost setPosASL _pos;
            };

            private _price = getNumber (_cfg >> "Items" >> life_cp_item >> "price");
            _status = switch (true) do {
                case (life_cp_pending): {"STR_CP_Wait"};
                case (_blocked): {"STR_CP_Blocked"};
                case ((count (call _fnc_mine)) >= getNumber (_cfg >> "maxObjects")): {"STR_CP_LimitShort"};
                case (BANK < _price): {"STR_CP_NoMoney"};
                case ((player distance2D (ASLToAGL _pos)) > getNumber (_cfg >> "placeRange")): {"STR_CP_TooFar"};
                case !(([_pos] call life_fnc_cpInZone) isEqualTo ""): {"STR_CP_InZone"};
                default {""};
            };
        };
        life_cp_status = _status;

        //--- Panel text, and hide other units (a few times a second)
        if (diag_tickTime >= life_cp_nextUI) then {
            life_cp_nextUI = diag_tickTime + 0.2;
            {
                if (!(_x isEqualTo player) && {!isObjectHidden _x}) then {
                    _x hideObject true;
                    life_cp_hidden pushBack _x;
                };
            } forEach (allUnits + allDeadMen);

            private _display = findDisplay IDD;
            if (isNull _display) exitWith {};
            private _itemCfg = _cfg >> "Items" >> life_cp_item;
            private _name = getText (_itemCfg >> "displayName");
            if (isLocalized _name) then {_name = localize _name;};
            private _lines = [];
            if !(life_cp_item isEqualTo "") then {
                _lines pushBack format ["<t font='RobotoCondensedBold'>%1</t> <t color='#B5B5B5'>$%2</t>",_name,[getNumber (_itemCfg >> "price")] call life_fnc_numberText];
            };
            _lines pushBack format [localize "STR_CP_Placed_Count",count (call _fnc_mine),getNumber (_cfg >> "maxObjects")];
            _lines pushBack format [localize "STR_CP_Bank",[BANK] call life_fnc_numberText];
            _lines pushBack (if (_status isEqualTo "") then {format ["<t color='#3BFF5C'>%1</t>",localize "STR_CP_CanPlace"]} else {format ["<t color='#FF4D4D'>%1</t>",localize _status]});
            if !(isNull life_cp_hover) then {
                (life_cp_hover getVariable ["life_cp",["","",""]]) params ["","_by","_hName"];
                _lines pushBack format ["<t color='#FFB347'>%1</t>",format [localize "STR_CP_HoverRemove",_hName,_by]];
            };
            (_display displayCtrl IDC_INFO) ctrlSetStructuredText parseText format ["<t size='0.85'>%1</t>",_lines joinString "<br/>"];
        };
    };

    //Label on the checkpoint item under the mouse
    case "draw": {
        if (!life_cp_active || {isNull life_cp_hover}) exitWith {};
        (life_cp_hover getVariable ["life_cp",["","",""]]) params ["","_by","_name"];
        drawIcon3D ["\A3\ui_f\data\map\markers\military\dot_CA.paa",[1,0.7,0.3,1],life_cp_hover modelToWorldVisual [0,0,1],0.5,0.5,0,
            format [localize "STR_CP_HoverRemove",_name,_by],1,0.035,"RobotoCondensed","center"];
    };
};
