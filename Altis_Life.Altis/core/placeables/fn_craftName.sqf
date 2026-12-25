/*
    File: fn_craftName.sqf

    Description:
    Crafting (Config_Crafting.hpp): a recipe's name. Always the name of the virtual
    item it makes (its result[], Config_vItems.hpp displayName).

    PARAMETERS:
        0: STRING - Recipe class

    RETURNS:
        STRING
*/
params [["_recipe","",[""]]];
private _item = (getArray (missionConfigFile >> "Crafting" >> "Recipes" >> _recipe >> "result")) param [0,""];
private _name = getText (missionConfigFile >> "VirtualItems" >> _item >> "displayName");
if (isLocalized _name) then {_name = localize _name;};
[_name,_recipe] select (_name isEqualTo "")
