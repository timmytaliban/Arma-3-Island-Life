/*
    Evidence Bag menu (core\cop\fn_evidenceMenu.sqf). Same size as the interaction menu (pInteraction.hpp).
        Top      vItems (3901) / Gear (3902), and what's being searched (3903)
        Middle   Scrolling list (3904). Its rows are made by the script from the Life_Evidence* classes below
        Bottom   Close, Seize (3905)
*/
#define EVX 0.35
#define EVY 0.2
#define EVW 0.46
#define EV_COLOUR "(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])"

//--- List rows (ctrlCreate)
class Life_EvidenceTick: Life_Checkbox {
    w = 0.03;
    h = 0.04;
};

class Life_EvidenceIcon: Life_RscPictureKeepAspect {
    idc = -1;
    text = "";
    colorText[] = {1,1,1,1};
    colorBackground[] = {0,0,0,0};
};

class Life_EvidenceText: Life_RscText {
    idc = -1;
    sizeEx = 0.033;
};

class Life_EvidenceAmount: Life_RscEdit {
    idc = -1;
    x = 0;
    y = 0;
    w = 0.07;
    h = 0.034;
    sizeEx = 0.03;
    text = "";
};

class life_evidence_menu {
    idd = 3900;
    name = "life_evidence_menu";
    movingEnable = 0;
    enableSimulation = 1;

    class controlsBackground {
        class TitleBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {EV_COLOUR, "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            x = EVX;
            y = EVY;
            w = EVW;
            h = 0.04;
        };

        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = EVX;
            y = EVY + 0.044;
            w = EVW;
            h = 0.562;
        };

        class Title: Life_RscTitle {
            idc = -1;
            text = "$STR_Item_EvidenceBag";
            x = EVX;
            y = EVY;
            w = EVW;
            h = 0.04;
        };
    };

    class controls {
        class TabItems: Life_RscButtonMenu {
            idc = 3901;
            text = "$STR_Evi_vItems";
            colorBackground[] = {EV_COLOUR, 0.5};
            onButtonClick = "[""tab"",""v""] call life_fnc_evidenceMenu;";
            x = EVX + 0.01;
            y = EVY + 0.055;
            w = 0.215;
            h = 0.038;
        };

        class TabGear: TabItems {
            idc = 3902;
            text = "$STR_Evi_Gear";
            onButtonClick = "[""tab"",""g""] call life_fnc_evidenceMenu;";
            x = EVX + 0.235;
        };

        class SourceText: Life_RscText {
            idc = 3903;
            sizeEx = 0.033;
            x = EVX + 0.01;
            y = EVY + 0.097;
            w = 0.44;
            h = 0.035;
        };

        class ItemList: Life_RscControlsGroup {
            idc = 3904;
            x = EVX + 0.01;
            y = EVY + 0.135;
            w = 0.44;
            h = 0.46;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = EVX;
            y = EVY + 0.61;
            w = 0.15625;
            h = 0.04;
        };

        class ButtonSeize: Life_RscButtonMenu {
            idc = 3905;
            text = "$STR_Evi_Seize";
            colorBackground[] = {EV_COLOUR, 0.5};
            onButtonClick = "[""seize""] call life_fnc_evidenceMenu;";
            x = EVX + EVW - 0.15625;
            y = EVY + 0.61;
            w = 0.15625;
            h = 0.04;
        };
    };
};

#undef EVX
#undef EVY
#undef EVW
#undef EV_COLOUR
