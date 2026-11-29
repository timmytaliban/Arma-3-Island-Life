/*
    Admin Weather / Time dialog (opened from the admin menu).
    Handled by fn_adminEnvironment.sqf. Changes go through the server
    (TON_fnc_adminSetEnvironment) so they affect every player.

    Layout:
        Weather - 2 x 2 grid of buttons, each applies straight away
        Time    - slider (00:00 - 23:59) | value | Set
        Fog     - slider (0 - 100%)      | value | Set
*/
#define ENV_ROW_H 0.028

class Life_Admin_Environment {
    idd = 9930;
    name = "life_admin_environment";
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "[""init""] spawn life_fnc_adminEnvironment;";

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.7])"};
            idc = -1;
            text = "$STR_Admin_Environment";
            x = 0.375 * safezoneW + safezoneX;
            y = 0.355 * safezoneH + safezoneY;
            w = 0.25 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = 0.375 * safezoneW + safezoneX;
            y = 0.377 * safezoneH + safezoneY;
            w = 0.25 * safezoneW;
            h = 0.285 * safezoneH;
        };

        class WeatherHeader: Life_RscText {
            idc = -1;
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            text = "$STR_Admin_Weather";
            x = 0.3825 * safezoneW + safezoneX;
            y = 0.385 * safezoneH + safezoneY;
            w = 0.235 * safezoneW;
            h = 0.022 * safezoneH;
        };

        class TimeHeader: WeatherHeader {
            text = "$STR_Admin_Time";
            y = 0.49 * safezoneH + safezoneY;
        };

        class FogHeader: WeatherHeader {
            text = "$STR_Admin_Fog";
            y = 0.56 * safezoneH + safezoneY;
        };
    };

    class controls {
        //Weather: 2 x 2 grid, each applies straight away
        class ButtonClear: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Admin_Weather_Clear";
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.3843])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.7019])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.8862])", 0.5};
            onButtonClick = "[""weather"",0] call life_fnc_adminEnvironment;";
            x = 0.3825 * safezoneW + safezoneX;
            y = 0.415 * safezoneH + safezoneY;
            w = 0.115 * safezoneW;
            h = ENV_ROW_H * safezoneH;
        };

        class ButtonOvercast: ButtonClear {
            text = "$STR_Admin_Weather_Overcast";
            onButtonClick = "[""weather"",1] call life_fnc_adminEnvironment;";
            x = 0.5025 * safezoneW + safezoneX;
        };

        class ButtonRain: ButtonClear {
            text = "$STR_Admin_Weather_Rain";
            onButtonClick = "[""weather"",2] call life_fnc_adminEnvironment;";
            y = 0.45 * safezoneH + safezoneY;
        };

        class ButtonStorm: ButtonClear {
            text = "$STR_Admin_Weather_Storm";
            onButtonClick = "[""weather"",3] call life_fnc_adminEnvironment;";
            x = 0.5025 * safezoneW + safezoneX;
            y = 0.45 * safezoneH + safezoneY;
        };

        //Time: slider from 00:00 to 23:59 (in minutes)
        class TimeSlider: life_RscXSliderH {
            idc = 9931;
            text = "";
            onSliderPosChanged = "[""slider"",_this select 1] call life_fnc_adminEnvironment;";
            x = 0.3825 * safezoneW + safezoneX;
            y = 0.52 * safezoneH + safezoneY;
            w = 0.12 * safezoneW;
            h = ENV_ROW_H * safezoneH;
        };

        class TimeValue: Life_RscText {
            idc = 9932;
            text = "00:00";
            style = 2; //centred
            x = 0.5075 * safezoneW + safezoneX;
            y = 0.52 * safezoneH + safezoneY;
            w = 0.045 * safezoneW;
            h = ENV_ROW_H * safezoneH;
        };

        class ButtonSetTime: ButtonClear {
            text = "$STR_Admin_Set";
            onButtonClick = "[""time""] call life_fnc_adminEnvironment;";
            x = 0.5575 * safezoneW + safezoneX;
            y = 0.52 * safezoneH + safezoneY;
            w = 0.06 * safezoneW;
        };

        //Fog: slider from 0 to 100%
        class FogSlider: TimeSlider {
            idc = 9933;
            onSliderPosChanged = "[""fogslider"",_this select 1] call life_fnc_adminEnvironment;";
            y = 0.59 * safezoneH + safezoneY;
        };

        class FogValue: TimeValue {
            idc = 9934;
            text = "0%";
            y = 0.59 * safezoneH + safezoneY;
        };

        class ButtonSetFog: ButtonSetTime {
            onButtonClick = "[""fog""] call life_fnc_adminEnvironment;";
            y = 0.59 * safezoneH + safezoneY;
        };

        class ButtonClose: Life_RscButtonMenu {
            idc = -1;
            text = "$STR_Global_Close";
            onButtonClick = "closeDialog 0;";
            x = 0.5025 * safezoneW + safezoneX;
            y = 0.627 * safezoneH + safezoneY;
            w = 0.115 * safezoneW;
            h = ENV_ROW_H * safezoneH;
        };
    };
};
