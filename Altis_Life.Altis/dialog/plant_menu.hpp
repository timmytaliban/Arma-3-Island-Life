/*
    Planting System: a plant's interaction menu (core\planting\fn_plantMenu.sqf).
    Same look as the player / vehicle interaction menus (pInteraction.hpp).
*/
//Centred on the screen: PM_X = (1 - PM_W) / 2, PM_Y = (1 - total height 0.33) / 2
#define PM_X 0.25
#define PM_Y 0.335
#define PM_W 0.5
#define PM_BTN_W ((PM_W - 0.006) / 3)

class life_plant_menu {
    idd = 3700;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "life_plant_target = objNull;";

    class controlsBackground {
        class TitleBackground: life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            x = PM_X;
            y = PM_Y;
            w = PM_W;
            h = (1 / 25);
        };

        class MainBackground: life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = PM_X;
            y = PM_Y + (11 / 250);
            w = PM_W;
            h = 0.24;
        };

        class Title: life_RscTitle {
            idc = -1;
            colorBackground[] = {0,0,0,0};
            text = "$STR_Plant_Title";
            x = PM_X;
            y = PM_Y;
            w = PM_W;
            h = (1 / 25);
        };
    };

    class controls {
        class Info: Life_RscStructuredText {
            idc = 3701;
            text = "";
            x = PM_X + 0.01;
            y = PM_Y + (11 / 250) + 0.01;
            w = PM_W - 0.02;
            h = 0.22;
        };

        class ButtonHarvest: Life_RscButtonMenu {
            idc = 3702;
            text = "$STR_Plant_Harvest";
            onButtonClick = "[""harvest""] call life_fnc_plantMenu;";
            x = PM_X;
            y = PM_Y + (11 / 250) + 0.244;
            w = PM_BTN_W;
            h = (1 / 25);
        };

        class ButtonBurn: Life_RscButtonMenu {
            idc = 3703;
            text = "$STR_Plant_Burn";
            onButtonClick = "[""burn""] call life_fnc_plantMenu;";
            x = PM_X + PM_BTN_W + 0.003;
            y = PM_Y + (11 / 250) + 0.244;
            w = PM_BTN_W;
            h = (1 / 25);
        };

        class ButtonExit: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Plant_Exit";
            onButtonClick = "closeDialog 0;";
            x = PM_X + (2 * (PM_BTN_W + 0.003));
            y = PM_Y + (11 / 250) + 0.244;
            w = PM_BTN_W;
            h = (1 / 25);
        };
    };
};
