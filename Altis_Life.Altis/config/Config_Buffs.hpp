/*
    File: Config_Buffs.hpp

    Timed effects (buffs) from usable items: drugs, vitamins, steroids, ...
    Give one to a player with:  ["vitamins"] call life_fnc_buffApply;
    A virtual item uses one through its "buff" entry in Config_vItems.hpp.

    EFFECTS (leave one out = no effect)
        stamina = 0.10;   //+10% stamina: it drains 1.1x slower. Negative = drains faster (e.g. -0.2)
        sway    = -0.10;  //-10% weapon sway. Positive = more sway
        thirst  = 1.5;    //Thirst consumption rate: 1.5 = +50% (faster), 0.5 = -50% (slower)
        hunger  = 1.25;   //Hunger consumption rate (same as thirst)
        limbProtect = 1;  //1 = arms / legs can't be injured
        Effects from different buffs add up (stamina) or multiply (sway, thirst, hunger).
        In the hover box over the HUD icons (fn_buffTooltips.sqf) each effect line is green when
        it helps (more stamina, less sway, slower thirst / hunger, limb protection) and red when it hurts.

    HOW LONG
        duration = 600;   //Seconds

    STACKING RULES
        reuse = "refresh";  //Using it again while it's active: "refresh" = restart the timer (no stacking),
                            //"extend" = add the duration on top, "block" = not allowed until it wears off
        maxDuration = 0;    //With "extend": the most time it can have left (seconds, 0 = no limit)
        group = "";         //Buffs with the same group never stack: using one ends the others in the group
        cancels[] = {};     //Using this buff ends these buffs
        cancelledBy[] = {}; //This buff ends when one of these is used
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
        useEffectTime = 3;              //Seconds the visual effect lasts. Up to 8: it fades out over that time;
                                        //longer (e.g. 30): full strength, then fades out over the last 5 s
        useAfterEffect = "";            //(Optional) A longer, subtle visual change at the same time: "tint_green",
                                        //"chroma_light", "tint_dull" (fn_buffUseEffect.sqf)
        useAfterEffectTime = 90;        //Seconds it lasts
        useSmoke[] = {};                //(Optional) Smoke on them after taking it, colour RGBA, e.g. {0,1,0,0.5} green
                                        //(fn_drugSmoke.sqf: the editor's Smoke module settings)
        useSmokeTime = 5;               //Seconds of smoke
        Both visual effects end straight away if the buff ends (Heal, death, wearing off, cancelled).
*/
class Buffs {
    //Can't be stacked; ends if any other drug is taken
    class vitamins {
        displayName = "STR_Buff_Vitamins";
        duration = 900;
        stamina = 0.05;
        sway = -0.05;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        cancelledBy[] = { "steroids", "marijuana", "cocaine", "heroin" };
        blockedBy[] = {};
        icon = "";
        iconColour[] = {0.45,1,0.45,1}; //Light green

        useTime = 3;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_TakingItem";
        barColour[] = {0.2,0.75,0.25,0.85}; //Green
        useEffect = "bright";
        useEffectTime = 2;
    };

    //Can't be stacked; ends if any other drug is taken
    class steroids {
        displayName = "STR_Buff_Steroids";
        duration = 600;
        stamina = 0.10;
        sway = -0.10;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        cancelledBy[] = { "vitamins", "marijuana", "cocaine", "heroin" };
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

    //Can't be stacked; not ended by other drugs
    class marijuana {
        displayName = "STR_Item_Marijuana";
        duration = 600;
        sway = -0.50;
        hunger = 1.25;
        thirst = 1.10;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        cancelledBy[] = {};
        blockedBy[] = {};
        icon = "";
        iconColour[] = {0.25,0.7,0.25,1}; //Dark green

        useTime = 15;
        useSmoke[] = {0, 1, 0, 0.5}; //Green smoke on them for useSmokeTime seconds after taking it (RGBA)
        useSmokeTime = 5;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_SmokingItem";
        barColour[] = {0.3,0.6,0.2,0.85}; //Dark green
        useEffect = "blur";
        useEffectTime = 15; //Seconds of the main visual effect
        useAfterEffect = "tint_green"; //Longer, subtle visual change
        useAfterEffectTime = 90;
    };

    //Can't be stacked; not ended by other drugs
    class cocaine {
        displayName = "STR_Item_CocaineP";
        duration = 600;
        stamina = 0.50;
        sway = 0.10;
        thirst = 1.50;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        cancelledBy[] = {};
        blockedBy[] = {};
        icon = "";
        iconColour[] = {0.9,0.9,1,1}; //White

        useTime = 10;
        useSmoke[] = {1, 1, 1, 0.5}; //White smoke on them for useSmokeTime seconds after taking it (RGBA)
        useSmokeTime = 5;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_TakingItem";
        barColour[] = {0.8,0.8,0.9,0.85}; //White
        useEffect = "bright";
        useEffectTime = 15; //Seconds of the main visual effect
        useAfterEffect = "chroma_light"; //Longer, subtle visual change
        useAfterEffectTime = 90;
    };

    //Can't be stacked; not ended by other drugs
    class heroin {
        displayName = "STR_Item_HeroinP";
        duration = 600;
        limbProtect = 1;
        sway = 0.20;
        stamina = -0.20;
        reuse = "refresh";
        maxDuration = 0;
        group = "";
        cancels[] = {};
        cancelledBy[] = {};
        blockedBy[] = {};
        icon = "";
        iconColour[] = {0.75,0.45,0.9,1}; //Purple

        useTime = 30;
        useSmoke[] = {0.6, 0.2, 0.8, 0.5}; //Purple smoke on them for useSmokeTime seconds after taking it (RGBA)
        useSmokeTime = 5;
        useAnims[] = {"AinvPknlMstpSnonWnonDnon_medic_1"};
        useLabel = "STR_ISTR_InjectingItem";
        barColour[] = {0.6,0.35,0.75,0.85}; //Purple
        useEffect = "wobble";
        useEffectTime = 15; //Seconds of the main visual effect
        useAfterEffect = "tint_dull"; //Longer, subtle visual change
        useAfterEffectTime = 90;
    };
};
