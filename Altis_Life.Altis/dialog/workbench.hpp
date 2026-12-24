/*
    The workbench (crafting) menu. Opened by a workbench's Use (core\placeables\fn_workbenchUse.sqf),
    run by core\placeables\fn_craftMenu.sqf. Recipes: config\Config_Crafting.hpp.
        Inventory (3801, the storage)  |  Tools (3802, the crafting tools in the storage)
        Centre (60 / 40):  Description (3805) with amount (3807), Max (3809), Craft (3808)
                 Crafting Queue: progress text (3820) and bar (3821), queue (3822), Cancel (3823)
        Right:   Recipe Book (3804)
    Title bar: storage used (3830).
*/
#define WB_COLOUR "(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])"
#define WB_X(v) (v * safezoneW + safezoneX)
#define WB_Y(v) (v * safezoneH + safezoneY)
#define WB_W(v) (v * safezoneW)
#define WB_H(v) (v * safezoneH)

class life_workbench_menu {
    idd = 3800;
    name = "life_workbench_menu";
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "life_craft_bench = objNull;";

    class controlsBackground {
        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = WB_X(0.1);
            y = WB_Y(0.12);
            w = WB_W(0.8);
            h = WB_H(0.76);
        };

        class TitleBar: Life_RscText {
            idc = -1;
            colorBackground[] = {WB_COLOUR, "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            text = "";
            x = WB_X(0.1);
            y = WB_Y(0.098);
            w = WB_W(0.8);
            h = WB_H(0.022);
        };

        class TitleText: Life_RscText {
            idc = -1;
            text = "$STR_Craft_Title";
            x = WB_X(0.1);
            y = WB_Y(0.098);
            w = WB_W(0.2);
            h = WB_H(0.022);
        };

        //Storage used, right end of the title bar (left of the X)
        class WeightText: Life_RscText {
            idc = 3830;
            style = 1;
            text = "";
            x = WB_X(0.6);
            y = WB_Y(0.098);
            w = WB_W(0.284);
            h = WB_H(0.022);
        };

        //--- Headers
        class InventoryHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {WB_COLOUR, 0.5};
            text = "$STR_Craft_Inventory";
            x = WB_X(0.108);
            y = WB_Y(0.128);
            w = WB_W(0.16);
            h = WB_H(0.022);
        };

        class ToolsHeader: InventoryHeader {
            text = "$STR_Craft_Tools";
            x = WB_X(0.276);
        };

        class DescriptionHeader: InventoryHeader {
            text = "$STR_Craft_Description";
            x = WB_X(0.444);
            w = WB_W(0.296);
        };

        class QueueHeader: InventoryHeader {
            text = "$STR_Craft_Queue";
            x = WB_X(0.444);
            y = WB_Y(0.576);
            w = WB_W(0.296);
        };

        class RecipeHeader: InventoryHeader {
            text = "$STR_Craft_RecipeBook";
            x = WB_X(0.748);
            w = WB_W(0.144);
        };

        class DescriptionBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.4};
            text = "";
            x = WB_X(0.444);
            y = WB_Y(0.152);
            w = WB_W(0.296);
            h = WB_H(0.38);
        };
    };

    class controls {
        //--- Left: the workbench's storage
        class InventoryList: Life_RscListBox {
            idc = 3801;
            sizeEx = 0.033;
            x = WB_X(0.108);
            y = WB_Y(0.152);
            w = WB_W(0.16);
            h = WB_H(0.718);
        };

        //--- Tools: the crafting tools in the storage (a list only)
        class ToolsList: InventoryList {
            idc = 3802;
            x = WB_X(0.276);
        };

        //--- Centre, top 60%: the selected recipe
        class DescriptionGroup: Life_RscControlsGroup {
            idc = 3806;
            x = WB_X(0.444);
            y = WB_Y(0.152);
            w = WB_W(0.296);
            h = WB_H(0.38);

            class controls {
                class DescriptionText: Life_RscStructuredText {
                    idc = 3805;
                    text = "";
                    x = 0.005;
                    y = 0.005;
                    w = WB_W(0.296) - 0.03;
                    h = WB_H(0.38) - 0.01;
                };
            };
        };

        class CraftAmount: Life_RscEdit {
            idc = 3807;
            text = "1";
            sizeEx = 0.03;
            tooltip = "$STR_Craft_Amount_Tip";
            x = WB_X(0.444);
            y = WB_Y(0.538);
            w = WB_W(0.05);
            h = WB_H(0.028);
        };

        class CraftMax: Life_RscButtonMenu {
            idc = 3809;
            text = "$STR_Craft_Max";
            tooltip = "$STR_Craft_Max_Tip";
            colorBackground[] = {WB_COLOUR, 0.5};
            onButtonClick = "[""max""] call life_fnc_craftMenu;";
            x = WB_X(0.498);
            y = WB_Y(0.538);
            w = WB_W(0.05);
            h = WB_H(0.028);
        };

        class CraftButton: CraftMax {
            idc = 3808;
            text = "$STR_Craft_Craft";
            tooltip = "";
            onButtonClick = "[""craft""] call life_fnc_craftMenu;";
            x = WB_X(0.552);
            w = WB_W(0.188);
        };

        //--- Centre, bottom 40%: the queue
        class ProgressText: Life_RscText {
            idc = 3820;
            text = "";
            sizeEx = 0.03;
            x = WB_X(0.444);
            y = WB_Y(0.6);
            w = WB_W(0.296);
            h = WB_H(0.022);
        };

        class ProgressBar: Life_RscProgress {
            idc = 3821;
            x = WB_X(0.444);
            y = WB_Y(0.624);
            w = WB_W(0.296);
            h = WB_H(0.008);
        };

        class QueueList: Life_RscListBox {
            idc = 3822;
            sizeEx = 0.033;
            x = WB_X(0.444);
            y = WB_Y(0.638);
            w = WB_W(0.296);
            h = WB_H(0.202);
        };

        class CancelButton: Life_RscButtonMenu {
            idc = 3823;
            text = "$STR_Craft_Cancel";
            colorBackground[] = {WB_COLOUR, 0.5};
            onButtonClick = "[""cancel""] call life_fnc_craftMenu;";
            x = WB_X(0.444);
            y = WB_Y(0.846);
            w = WB_W(0.145);
            h = WB_H(0.024);
        };

        //--- Right: Recipe Book
        class RecipeList: Life_RscListBox {
            idc = 3804;
            sizeEx = 0.033;
            onLBSelChanged = "[""recipe""] call life_fnc_craftMenu;";
            x = WB_X(0.748);
            y = WB_Y(0.152);
            w = WB_W(0.144);
            h = WB_H(0.688);
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = WB_X(0.748);
            y = WB_Y(0.846);
            w = WB_W(0.144);
            h = WB_H(0.024);
        };

        //Small "X" in the top right corner of the title bar
        class ButtonCloseX: Life_RscButton {
            idc = -1;
            type = 1;
            text = "X";
            tooltip = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            colorBackground[] = {0,0,0,0};
            colorBackgroundActive[] = {0.8,0.15,0.15,0.8};
            colorFocused[] = {0,0,0,0};
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
            x = WB_X(0.886);
            y = WB_Y(0.098);
            w = WB_W(0.014);
            h = WB_H(0.022);
        };
    };
};

#undef WB_X
#undef WB_Y
#undef WB_W
#undef WB_H
#undef WB_COLOUR
