/*
    File: fn_plantLoop.sqf

    Description:
    Planting System: runs while there are plants (started by fn_plantPlace.sqf).
    Every few seconds it raises each growing plant out of the ground (from growDepth
    under it to ground level once grown) and removes plants that have rotted
    (rotTime seconds after planting; mission Config_Planting.hpp). Stops when no
    plants are left.
*/
private _cfg = missionConfigFile >> "Planting";
private _depth = getNumber (_cfg >> "growDepth") max 0;

for "_i" from 0 to 1 step 0 do {
    uiSleep 5;
    //Stop when none are left (in one step, so a plant planted right now still starts a new loop)
    private _stop = false;
    isNil {
        life_plants = (missionNamespace getVariable ["life_plants",[]]) select {!isNull _x};
        if (life_plants isEqualTo []) then {life_plant_loop = nil; _stop = true;};
    };
    if (_stop) exitWith {};

    {
        private _plant = _x;
        (_plant getVariable ["life_plant",[]]) params [["_type","",[""]],["_uid",""],["_name",""],["_planted",0]];
        private _plantCfg = _cfg >> "Plants" >> _type;
        private _age = serverTime - _planted;

        if (!isClass _plantCfg || {_age >= getNumber (_plantCfg >> "rotTime")}) then {
            diag_log format ["[PLANTING] %1's %2 rotted at %3",_name,_type,mapGridPosition _plant];
            deleteVehicle _plant;
        } else {
            if (_depth > 0) then { //Rising out of the ground (growDepth)
                private _grown = (_age / ((getNumber (_plantCfg >> "growTime")) max 1)) min 1;
                private _z = (getNumber (_plantCfg >> "heightOffset")) - (_depth * (1 - _grown));
                private _now = getPosATL _plant;
                if (abs ((_now select 2) - _z) > 0.01) then {_plant setPosATL [_now select 0,_now select 1,_z];};
            };
        };
    } forEach (+life_plants);
};
