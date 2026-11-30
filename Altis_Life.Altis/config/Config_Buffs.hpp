/*
    File: Config_Buffs.hpp

    Timed effects (buffs) from usable items: drugs, vitamins, steroids, ...
    Give one to a player with:  ["vitamins"] call life_fnc_buffApply;
    A virtual item uses one through its "buff" entry in Config_vItems.hpp.

    EFFECTS (leave one out = no effect)
        stamina = 0.10;   //+10% stamina: it drains 1.1x slower. Negative = drains faster (e.g. -0.2)
        sway    = -0.10;  //-10% weapon sway. Positive = more sway
        thirst  = 1;      //Thirst speed multiplier: 2 = twice as fast, 0.5 = half as fast
        hunger  = 1;      //Hunger speed multiplier (same as thirst)
        Effects from different buffs add up (stamina) or multiply (sway, thirst, hunger).

    HOW LONG
        duration = 600;   //Seconds

    STACKING RULES
        reuse = "refresh";  //Using it again while it's active: "refresh" = restart the timer,
                            //"extend" = add the duration on top, "block" = not allowed until it wears off
        maxDuration = 0;    //With "extend": the most time it can have left (seconds, 0 = no limit)
        group = "";         //Buffs with the same group never stack: using one ends the others in the group
        cancels[] = {};     //Using this buff ends these buffs
        blockedBy[] = {};   //This buff can't be used while one of these is active

    HUD ICON (to the right of the HUD, up to 3 at once)
        icon = "";                      //Empty = the map's Medicine marker icon (loc_heal)
        iconColour[] = {1,1,1,1};       //RGBA
        The icon blinks in its last 30 seconds.

    USING THE ITEM (core\pmenu\fn_useBuffItem.sqf; the item needs buff = "..." in Config_vItems.hpp)
        useTime = 3;                    //Seconds the progress bar takes
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"}; //Cycled evenly over the time. {} = no animation
        useLabel = "STR_ISTR_TakingItem"; //Bar text (stringtable key or plain text), %1 = item name
        barColour[] = {0.2,0.75,0.25,0.85}; //Progress bar colour RGBA
        useEffect = "";                 //Screen effect when it kicks in: "", "blur", "chroma", "bright", "wobble"
                                        //(core\buffs\fn_buffUseEffect.sqf, add more there)
        useEffectTime = 3;              //Seconds the effect takes to fade
*/
class Buffs {
    class vitamins {
        displayName = "STR_Buff_Vitamins";
        duration = 600;
        stamina = 0.10;
        sway = -0.10;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        blockedBy[] = { "steroids" }; //Pointless on steroids (they already do more)
        icon = "";
        iconColour[] = {0.45,1,0.45,1}; //Green

        useTime = 3;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_TakingItem";
        barColour[] = {0.2,0.75,0.25,0.85}; //Green
        useEffect = "bright";
        useEffectTime = 2;
    };

    class steroids {
        displayName = "STR_Buff_Steroids";
        duration = 300;
        stamina = 0.20;
        sway = -0.10;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = { "vitamins" }; //Replaces vitamins
        blockedBy[] = {};
        icon = "";
        iconColour[] = {1,0.8,0.3,1}; //Orange

        useTime = 4;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_InjectingItem";
        barColour[] = {0.9,0.55,0.1,0.85}; //Orange
        useEffect = "chroma";
        useEffectTime = 4;
    };
};
