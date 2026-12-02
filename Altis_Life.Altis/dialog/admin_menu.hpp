/*
    Admin menu layout:
        Left   - Command list (2912), filled by fn_adminMenu.sqf based on admin level.
                 Double-click a command, or select it and press Execute, to run it.
        Centre - Selected player's info (2903), filled by fn_adminQuery / fn_adminInfo.
                 Swapped for the Virtual Items or License panels by fn_adminSetPanel.sqf.
        Right  - Online player list (2902). Commands act on the player selected here.
*/
class life_admin_menu {
    idd = 2900;
    name= "life_admin_menu";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[] spawn life_fnc_adminMenu;";

    class controlsBackground {
        class MainBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = 0.2675 * safezoneW + safezoneX;
            y = 0.182 * safezoneH + safezoneY;
            w = 0.465 * safezoneW;
            h = 0.658 * safezoneH;
        };

        class Life_RscTitleBackground: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            text = "$STR_Admin_Title";
            x = 0.2675 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.465 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class CommandsHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Commands";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class InfoHeader: Life_RscText {
            idc = 2917; //Text switches to "Virtual Items" in item mode (fn_adminVItems.sqf)
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_PlayerInfo";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PlayersHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Players";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.19 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };

    class controls {
        //Left: scrollable command list
        class CommandList_Admin: Life_RscListBox {
            idc = 2912;
            text = "";
            sizeEx = 0.035;
            onLBDblClick = "[] call life_fnc_adminExecute;";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.58 * safezoneH;
        };

        //Centre: selected player's info.
        //Top rows: Name / Steam Name / Steam ID in read-only boxes (select + Ctrl+C to copy), then Wanted.
        //Filled by fn_adminInfo.sqf and fn_adminWantedResult.sqf
        class InfoRowsBg_Admin: Life_RscText {
            idc = 2934;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.135 * safezoneH;
        };

        class InfoNameLabel_Admin: Life_RscText {
            idc = 2930;
            text = "$STR_Admin_InfoName";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.402 * safezoneW + safezoneX;
            y = 0.218 * safezoneH + safezoneY;
            w = 0.05 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class InfoName_Admin: Life_RscEdit {
            idc = 2927;
            text = "";
            canModify = 0;
            sizeEx = 0.03;
            colorBackground[] = {0,0,0,0.5};
            x = 0.453 * safezoneW + safezoneX;
            y = 0.218 * safezoneH + safezoneY;
            w = 0.145 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class InfoSteamLabel_Admin: InfoNameLabel_Admin {
            idc = 2931;
            text = "$STR_Admin_InfoSteam";
            y = 0.251 * safezoneH + safezoneY;
        };

        class InfoSteam_Admin: InfoName_Admin {
            idc = 2928;
            y = 0.251 * safezoneH + safezoneY;
        };

        class InfoUIDLabel_Admin: InfoNameLabel_Admin {
            idc = 2932;
            text = "$STR_Admin_InfoUID";
            y = 0.284 * safezoneH + safezoneY;
        };

        class InfoUID_Admin: InfoName_Admin {
            idc = 2929;
            y = 0.284 * safezoneH + safezoneY;
        };

        class InfoWanted_Admin: Life_RscStructuredText {
            idc = 2933;
            text = "";
            x = 0.402 * safezoneW + safezoneX;
            y = 0.318 * safezoneH + safezoneY;
            w = 0.196 * safezoneW;
            h = 0.03 * safezoneH;
        };

        //Side, money, gear and virtual inventory. Scrollable; fn_adminInfo.sqf grows the text to fit
        class PlayerBInfoBg: Life_RscText {
            idc = 2960;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = 0.4 * safezoneW + safezoneX;
            y = 0.35 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.445 * safezoneH;
        };

        class PlayerBInfoGroup: Life_RscControlsGroup {
            idc = 2959;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.35 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.445 * safezoneH;

            class Controls {
                class PlayerBInfo: Life_RscStructuredText {
                    idc = 2903;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 0.185 * safezoneW;
                    h = 0.445 * safezoneH;
                };
            };
        };

        //Centre (Virtual Items mode): item list, quantity, Spawn / Give.
        //Hidden until the Virtual Items command is run (fn_adminVItems.sqf)
        class VItemList_Admin: Life_RscListBox {
            idc = 2913;
            text = "";
            sizeEx = 0.035;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.46 * safezoneH;
        };

        class VItemAmount_Admin: Life_RscEdit {
            idc = 2914;
            text = "1";
            tooltip = "$STR_Admin_VItemsAmount_Tip";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.682 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class VItemSpawn_Admin: Life_RscButtonMenu {
            idc = 2915;
            text = "$STR_Admin_VItemsSpawn";
            tooltip = "$STR_Admin_VItemsSpawn_Tip";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[""spawn""] call life_fnc_adminVItems;";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.72 * safezoneH + safezoneY;
            w = 0.0975 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class VItemGive_Admin: VItemSpawn_Admin {
            idc = 2916;
            text = "$STR_Admin_VItemsGive";
            tooltip = "$STR_Admin_VItemsGive_Tip";
            onButtonClick = "[""give""] call life_fnc_adminVItems;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class VItemClose_Admin: VItemSpawn_Admin {
            idc = 2918;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
            onButtonClick = "[""info""] call life_fnc_adminSetPanel;";
            y = 0.755 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
        };

        //Centre (License mode): selected player's licenses, Give / Remove.
        //Hidden until the License Menu command is run (fn_adminLicenses.sqf)
        class LicenseList_Admin: VItemList_Admin {
            idc = 2919;
            h = 0.5 * safezoneH;
        };

        class LicenseGive_Admin: VItemSpawn_Admin {
            idc = 2920;
            text = "$STR_Admin_LicenseGive";
            tooltip = "$STR_Admin_LicenseGive_Tip";
            onButtonClick = "[""give""] call life_fnc_adminLicenses;";
            y = 0.722 * safezoneH + safezoneY;
        };

        class LicenseRemove_Admin: LicenseGive_Admin {
            idc = 2921;
            text = "$STR_Admin_LicenseRemove";
            tooltip = "$STR_Admin_LicenseRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminLicenses;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class LicenseClose_Admin: VItemClose_Admin {
            idc = 2922;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Blacklist mode): selected player's BLUFOR blacklist status, Blacklist / Remove.
        //Hidden until the Blacklist from BLUFOR command is run (fn_adminBlacklist.sqf)
        class BlacklistInfo_Admin: Life_RscStructuredText {
            idc = 2923;
            text = "";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.5 * safezoneH;
            colorBackground[] = {0,0,0,0.7};
        };

        class BlacklistSet_Admin: LicenseGive_Admin {
            idc = 2924;
            text = "$STR_Admin_BlacklistSet";
            tooltip = "$STR_Admin_BlacklistSet_Tip";
            onButtonClick = "[""set""] call life_fnc_adminBlacklist;";
        };

        class BlacklistRemove_Admin: LicenseRemove_Admin {
            idc = 2925;
            text = "$STR_Admin_BlacklistRemove";
            tooltip = "$STR_Admin_BlacklistRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminBlacklist;";
        };

        class BlacklistClose_Admin: VItemClose_Admin {
            idc = 2926;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Level mode): selected player's cop or medic level, a dropdown of levels, Set Level.
        //Hidden until Set BLUFOR Lvl / Set INDEP Lvl is run (fn_adminSetLevel.sqf)
        class LevelInfo_Admin: BlacklistInfo_Admin {
            idc = 2935;
            h = 0.457 * safezoneH;
        };

        class LevelCombo_Admin: Life_RscCombo {
            idc = 2936;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.682 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class LevelSet_Admin: VItemClose_Admin {
            idc = 2937;
            text = "$STR_Admin_LevelSet";
            tooltip = "$STR_Admin_LevelSet_Tip";
            onButtonClick = "[""set"",life_admin_levelMode] call life_fnc_adminSetLevel;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class LevelClose_Admin: VItemClose_Admin {
            idc = 2938;
            text = "$STR_Global_CloseMenu";
            tooltip = "$STR_Admin_LicenseClose_Tip";
        };

        //Centre (Comp mode): give money to yourself or the player selected on the right.
        //Hidden until the Comp command is run (fn_adminCompensate.sqf)
        class CompInfo_Admin: BlacklistInfo_Admin {
            idc = 2940;
            h = 0.1 * safezoneH;
        };

        class CompAmount_Admin: Life_RscEdit {
            idc = 2939;
            text = "";
            tooltip = "$STR_Admin_Amount";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.325 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class CompSelf_Admin: VItemClose_Admin {
            idc = 2941;
            text = "$STR_Admin_CompSelf";
            tooltip = "$STR_Admin_CompSelf_Tip";
            onButtonClick = "[""self""] spawn life_fnc_adminCompensate;";
            y = 0.365 * safezoneH + safezoneY;
        };

        class CompCash_Admin: CompSelf_Admin {
            idc = 2942;
            text = "$STR_Admin_CompCash";
            tooltip = "$STR_Admin_CompCash_Tip";
            onButtonClick = "[""cash""] spawn life_fnc_adminCompensate;";
            y = 0.4 * safezoneH + safezoneY;
        };

        class CompBank_Admin: CompSelf_Admin {
            idc = 2943;
            text = "$STR_Admin_CompBank";
            tooltip = "$STR_Admin_CompBank_Tip";
            onButtonClick = "[""bank""] spawn life_fnc_adminCompensate;";
            y = 0.435 * safezoneH + safezoneY;
        };

        class CompClose_Admin: VItemClose_Admin {
            idc = 2944;
        };

        //Centre (Weather / Time mode). Hidden until the Weather / Time command is run (fn_adminEnvironment.sqf)
        class EnvWeatherHeader_Admin: Life_RscText {
            idc = 2945;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Weather";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class EnvClear_Admin: VItemSpawn_Admin {
            idc = 2946;
            text = "$STR_Admin_Weather_Clear";
            tooltip = "";
            onButtonClick = "[""weather"",0] call life_fnc_adminEnvironment;";
            y = 0.242 * safezoneH + safezoneY;
        };

        class EnvOvercast_Admin: EnvClear_Admin {
            idc = 2947;
            text = "$STR_Admin_Weather_Overcast";
            onButtonClick = "[""weather"",1] call life_fnc_adminEnvironment;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class EnvRain_Admin: EnvClear_Admin {
            idc = 2948;
            text = "$STR_Admin_Weather_Rain";
            onButtonClick = "[""weather"",2] call life_fnc_adminEnvironment;";
            y = 0.277 * safezoneH + safezoneY;
        };

        class EnvStorm_Admin: EnvClear_Admin {
            idc = 2949;
            text = "$STR_Admin_Weather_Storm";
            onButtonClick = "[""weather"",3] call life_fnc_adminEnvironment;";
            x = 0.5025 * safezoneW + safezoneX;
            y = 0.277 * safezoneH + safezoneY;
        };

        class EnvTimeHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2950;
            text = "$STR_Admin_Time";
            y = 0.538 * safezoneH + safezoneY;
        };

        class EnvTimeSlider_Admin: life_RscXSliderH {
            idc = 2951;
            text = "";
            onSliderPosChanged = "[""slider"",_this select 1] call life_fnc_adminEnvironment;";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.565 * safezoneH + safezoneY;
            w = 0.11 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class EnvTimeValue_Admin: Life_RscText {
            idc = 2952;
            text = "00:00";
            style = 2; //centred
            x = 0.512 * safezoneW + safezoneX;
            y = 0.565 * safezoneH + safezoneY;
            w = 0.04 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class EnvTimeSet_Admin: EnvClear_Admin {
            idc = 2953;
            text = "$STR_Admin_Set";
            onButtonClick = "[""time""] call life_fnc_adminEnvironment;";
            x = 0.555 * safezoneW + safezoneX;
            y = 0.565 * safezoneH + safezoneY;
            w = 0.045 * safezoneW;
        };

        class EnvFogHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2954;
            text = "$STR_Admin_Fog";
            y = 0.317 * safezoneH + safezoneY;
        };

        class EnvFogSlider_Admin: EnvTimeSlider_Admin {
            idc = 2955;
            onSliderPosChanged = "[""fogslider"",_this select 1] call life_fnc_adminEnvironment;";
            y = 0.344 * safezoneH + safezoneY;
        };

        class EnvFogValue_Admin: EnvTimeValue_Admin {
            idc = 2956;
            text = "0%";
            y = 0.344 * safezoneH + safezoneY;
        };

        class EnvFogSet_Admin: EnvTimeSet_Admin {
            idc = 2957;
            onButtonClick = "[""fog""] call life_fnc_adminEnvironment;";
            y = 0.344 * safezoneH + safezoneY;
        };

        class EnvLightHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2967;
            text = "$STR_Admin_Lightning";
            y = 0.384 * safezoneH + safezoneY;
        };

        class EnvLightSlider_Admin: EnvTimeSlider_Admin {
            idc = 2968;
            onSliderPosChanged = "[""lightslider"",_this select 1] call life_fnc_adminEnvironment;";
            y = 0.411 * safezoneH + safezoneY;
        };

        class EnvLightValue_Admin: EnvTimeValue_Admin {
            idc = 2969;
            text = "0%";
            y = 0.411 * safezoneH + safezoneY;
        };

        class EnvLightSet_Admin: EnvTimeSet_Admin {
            idc = 2970;
            onButtonClick = "[""lightning""] call life_fnc_adminEnvironment;";
            y = 0.411 * safezoneH + safezoneY;
        };

        class EnvWindHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2971;
            text = "$STR_Admin_Wind";
            y = 0.451 * safezoneH + safezoneY;
        };

        class EnvWindSlider_Admin: EnvTimeSlider_Admin {
            idc = 2972;
            onSliderPosChanged = "[""windslider"",_this select 1] call life_fnc_adminEnvironment;";
            y = 0.478 * safezoneH + safezoneY;
        };

        class EnvWindValue_Admin: EnvTimeValue_Admin {
            idc = 2973;
            text = "0%";
            y = 0.478 * safezoneH + safezoneY;
        };

        class EnvWindSet_Admin: EnvTimeSet_Admin {
            idc = 2974;
            onButtonClick = "[""wind""] call life_fnc_adminEnvironment;";
            y = 0.478 * safezoneH + safezoneY;
        };

        class EnvClose_Admin: VItemClose_Admin {
            idc = 2958;
        };

        //Centre (Player Virtual Items mode): the selected player's virtual items with tick boxes
        //(double-click to tick), a quantity, a short justification and Remove.
        //Hidden until the Player Virtual Items command is run (fn_adminPlayerItems.sqf)
        class PItemList_Admin: VItemList_Admin {
            idc = 2961;
            onLBDblClick = "[""tick""] call life_fnc_adminPlayerItems;";
            h = 0.4 * safezoneH;
        };

        class PItemAmount_Admin: VItemAmount_Admin {
            idc = 2962;
            tooltip = "$STR_Admin_PItemsAmount_Tip";
            y = 0.622 * safezoneH + safezoneY;
        };

        class PItemJustifyHeader_Admin: Life_RscText {
            idc = 2965;
            text = "$STR_Police_RvJustification";
            colorText[] = {0.71,0.71,0.71,1};
            sizeEx = 0.03;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.655 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class PItemJustify_Admin: Life_RscEdit {
            idc = 2966;
            text = "";
            maxChars = 100;
            tooltip = "$STR_Admin_PItemsJustify_Tip";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.68 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class PItemRemove_Admin: VItemClose_Admin {
            idc = 2963;
            text = "$STR_Admin_PItemsRemove";
            tooltip = "$STR_Admin_PItemsRemove_Tip";
            onButtonClick = "[""remove""] call life_fnc_adminPlayerItems;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class PItemClose_Admin: VItemClose_Admin {
            idc = 2964;
        };

        //Centre (ESP mode): tick what to show, distance (slider or typed), All Off.
        //Hidden until the ESP command is run (fn_adminEsp.sqf)
        class EspShowHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2975;
            text = "$STR_Admin_EspShow";
            y = 0.215 * safezoneH + safezoneY;
        };

        class EspPlayersCheck_Admin: Life_Checkbox {
            idc = 2976;
            onCheckedChanged = "[""check"",0,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
            x = 0.402 * safezoneW + safezoneX;
            y = 0.245 * safezoneH + safezoneY;
            w = 0.0225 * safezoneH;
            h = 0.03 * safezoneH;
        };

        class EspPlayersLabel_Admin: Life_RscText {
            idc = 2977;
            text = "$STR_Admin_EspPlayers";
            colorText[] = {0.2,1,0.2,1}; //Green
            x = 0.402 * safezoneW + safezoneX + 0.026 * safezoneH;
            y = 0.245 * safezoneH + safezoneY;
            w = 0.17 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class EspVehiclesCheck_Admin: EspPlayersCheck_Admin {
            idc = 2978;
            onCheckedChanged = "[""check"",1,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
            y = 0.28 * safezoneH + safezoneY;
        };

        class EspVehiclesLabel_Admin: EspPlayersLabel_Admin {
            idc = 2979;
            text = "$STR_Admin_EspVehicles";
            colorText[] = {0.3,0.6,1,1}; //Blue
            y = 0.28 * safezoneH + safezoneY;
        };

        class EspObjectsCheck_Admin: EspPlayersCheck_Admin {
            idc = 2980;
            onCheckedChanged = "[""check"",2,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
            y = 0.315 * safezoneH + safezoneY;
        };

        class EspObjectsLabel_Admin: EspPlayersLabel_Admin {
            idc = 2981;
            text = "$STR_Admin_EspObjects";
            colorText[] = {1,0.9,0.2,1}; //Yellow
            y = 0.315 * safezoneH + safezoneY;
        };

        class EspItemsCheck_Admin: EspPlayersCheck_Admin {
            idc = 2982;
            onCheckedChanged = "[""check"",3,(_this select 1) isEqualTo 1] call life_fnc_adminEsp;";
            y = 0.35 * safezoneH + safezoneY;
        };

        class EspItemsLabel_Admin: EspPlayersLabel_Admin {
            idc = 2983;
            text = "$STR_Admin_EspItems";
            colorText[] = {1,0.4,0.85,1}; //Pink
            y = 0.35 * safezoneH + safezoneY;
        };

        class EspDistHeader_Admin: EnvWeatherHeader_Admin {
            idc = 2984;
            text = "$STR_Admin_EspDistance";
            y = 0.395 * safezoneH + safezoneY;
        };

        class EspDistSlider_Admin: EnvTimeSlider_Admin {
            idc = 2985;
            onSliderPosChanged = "[""slider"",_this select 1] call life_fnc_adminEsp;";
            y = 0.422 * safezoneH + safezoneY;
        };

        class EspDistValue_Admin: Life_RscEdit {
            idc = 2986;
            text = "1000";
            maxChars = 4;
            tooltip = "$STR_Admin_EspDistance_Tip";
            x = 0.512 * safezoneW + safezoneX;
            y = 0.422 * safezoneH + safezoneY;
            w = 0.04 * safezoneW;
            h = 0.028 * safezoneH;
        };

        class EspDistSet_Admin: EnvTimeSet_Admin {
            idc = 2987;
            onButtonClick = "[""set""] call life_fnc_adminEsp;";
            y = 0.422 * safezoneH + safezoneY;
        };

        class EspAllOff_Admin: VItemClose_Admin {
            idc = 2988;
            text = "$STR_Admin_EspAllOff";
            tooltip = "";
            onButtonClick = "[""alloff""] call life_fnc_adminEsp;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class EspClose_Admin: VItemClose_Admin {
            idc = 2995;
        };

        //Centre (Modify Cash / Bank Money mode): selected player's current amount, new amount, Set.
        //Hidden until Modify Cash Money / Modify Bank Money is run (fn_adminMoney.sqf)
        class MoneyInfo_Admin: BlacklistInfo_Admin {
            idc = 2989;
            h = 0.1 * safezoneH;
        };

        class MoneyAmount_Admin: CompAmount_Admin {
            idc = 2990;
            tooltip = "$STR_Admin_MoneyAmount_Tip";
        };

        class MoneySet_Admin: CompSelf_Admin {
            idc = 2991;
            text = "$STR_Admin_Set";
            tooltip = "";
            onButtonClick = "[""set""] call life_fnc_adminMoney;";
        };

        class MoneyClose_Admin: VItemClose_Admin {
            idc = 2992;
        };

        //Centre (Admin Logs mode, level 5): search box, log list (newest first), the selected line in full, Refresh.
        //Hidden until the Admin Logs command is run (fn_adminLogs.sqf)
        class LogsSearch_Admin: Life_RscEdit {
            idc = 2998;
            text = "";
            tooltip = "$STR_Admin_LogsSearch_Tip";
            onKeyUp = "[""fill""] call life_fnc_adminLogs;";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class LogsList_Admin: Life_RscListBox {
            idc = 2996;
            text = "";
            sizeEx = 0.03;
            onLBSelChanged = "[""select""] call life_fnc_adminLogs;";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.25 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.33 * safezoneH;
        };

        class LogsInfoBg_Admin: Life_RscText {
            idc = 3002;
            text = "";
            colorBackground[] = {0,0,0,0.7};
            x = 0.4 * safezoneW + safezoneX;
            y = 0.585 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.128 * safezoneH;
        };

        class LogsInfoGroup_Admin: Life_RscControlsGroup {
            idc = 3001;
            x = 0.4 * safezoneW + safezoneX;
            y = 0.585 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.128 * safezoneH;

            class Controls {
                class LogsInfo_Admin: Life_RscStructuredText {
                    idc = 2997;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 0.185 * safezoneW;
                    h = 0.125 * safezoneH;
                };
            };
        };

        class LogsRefresh_Admin: VItemClose_Admin {
            idc = 2999;
            text = "$STR_Admin_LogsRefresh";
            tooltip = "";
            onButtonClick = "[""refresh""] call life_fnc_adminLogs;";
            y = 0.72 * safezoneH + safezoneY;
        };

        class LogsClose_Admin: VItemClose_Admin {
            idc = 3000;
        };

        //Right: scrollable list of online players
        class PlayerList_Admin: Life_RscListBox {
            idc = 2902;
            text = "";
            sizeEx = 0.035;
            //Also refreshes the License / Blacklist panel when one is open
            onLBSelChanged = "[_this] spawn life_fnc_adminQuery; if (life_admin_licenseMode) then {[""refresh""] call life_fnc_adminLicenses;}; if (life_admin_blacklistMode) then {[""refresh""] call life_fnc_adminBlacklist;}; if !(life_admin_levelMode isEqualTo """") then {[""refresh"",life_admin_levelMode] call life_fnc_adminSetLevel;}; if (life_admin_compMode) then {[""select""] spawn life_fnc_adminCompensate;}; if (life_admin_pitemsMode) then {[""refresh""] call life_fnc_adminPlayerItems;}; if !(life_admin_moneyMode isEqualTo """") then {[""select""] call life_fnc_adminMoney;};";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.215 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.58 * safezoneH;
        };

        class ButtonExecute: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Execute";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[] call life_fnc_adminExecute;";
            x = 0.275 * safezoneW + safezoneX;
            y = 0.81 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = 0.605 * safezoneW + safezoneX;
            y = 0.81 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = 0.022 * safezoneH;
        };

        //Small "X" in the top right corner of the title bar
        class ButtonCloseX: Life_RscButton {
            idc = -1;
            type = 1; //CT_BUTTON (Life_RscButton doesn't set a type)
            text = "X";
            tooltip = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.8, 0.15, 0.15, 0.8};
            colorFocused[] = {0, 0, 0, 0};
            offsetX = 0;
            offsetY = 0;
            offsetPressedX = 0;
            offsetPressedY = 0;
            x = 0.7185 * safezoneW + safezoneX;
            y = 0.16 * safezoneH + safezoneY;
            w = 0.014 * safezoneW;
            h = 0.022 * safezoneH;
        };
    };
};
