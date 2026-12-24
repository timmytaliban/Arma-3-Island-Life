class life_progress {
    name = "life_progress";
    idd = 38200;
    fadein=0;
    duration = 99999999999;
    fadeout=0;
    movingEnable = 0;
    onLoad="uiNamespace setVariable ['life_progress',_this select 0]";
    objects[]={};

    class controlsBackground {
        class background: Life_RscText {
            idc = -1;
            colorBackground[] = {0,0,0,0.7};
            x = 0.38140 * safezoneW + safezoneX;
            y = 0.06 * safezoneH + safezoneY;
            w = 0.65;
            h = 0.05;
        };
        class ProgressBar: Life_RscProgress {
            idc = 38201;
            x = 0.38140 * safezoneW + safezoneX;
            y = 0.06 * safezoneH + safezoneY;
            w = 0.65;
            h = 0.05;
        };

        class ProgressText: Life_RscText {
            idc = 38202;
            text = "Servicing Chopper (50%)...";
            x = 0.386 * safezoneW + safezoneX;
            y = 0.0635 * safezoneH + safezoneY;
            w = 0.65;
            h = (1 / 25);
        };
    };
};

//Green "Healing" bar for medical items (fn_useMedical.sqf), just above the HUD at the bottom middle
class life_progress_heal {
    name = "life_progress_heal";
    idd = 38210;
    fadein = 0;
    duration = 99999999999;
    fadeout = 0;
    movingEnable = 0;
    onLoad = "uiNamespace setVariable ['life_progress_heal',_this select 0]";
    objects[] = {};

    class controlsBackground {
        class background: Life_RscText {
            idc = 38213;
            colorBackground[] = {0,0,0,0.7};
            x = 0.414815 * safezoneW + safezoneX;
            y = 0.928 * safezoneH + safezoneY;
            w = 0.170371 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class ProgressBar: Life_RscProgress {
            idc = 38211;
            colorBar[] = {0.2,0.75,0.25,0.85}; //Green
            x = 0.414815 * safezoneW + safezoneX;
            y = 0.928 * safezoneH + safezoneY;
            w = 0.170371 * safezoneW;
            h = 0.03 * safezoneH;
        };

        class ProgressText: Life_RscText {
            idc = 38212;
            colorBackground[] = {0,0,0,0}; //See-through: it's wider than the bar
            style = 2; //centred
            text = "";
            x = 0.3 * safezoneW + safezoneX; //Wider than the bar, so long messages (life_fnc_hudMessage) fit
            y = 0.928 * safezoneH + safezoneY;
            w = 0.4 * safezoneW;
            h = 0.03 * safezoneH;
        };
    };
};

class life_timer {
    name = "life_timer";
    idd = 38300;
    fadeIn = 1;
    duration = 99999999999;
    fadeout = 1;
    movingEnable = 0;
    onLoad = "uiNamespace setVariable ['life_timer',_this select 0]";
    objects[] = {};

    class controlsBackground {
        class TimerIcon: life_RscPicture {
            idc = -1;
            text = "\a3\ui_f\data\IGUI\RscTitles\MPProgress\timer_ca.paa";
            x = 0.00499997 * safezoneW + safezoneX;
            y = 0.291 * safezoneH + safezoneY;
            w = 0.04;
            h = 0.045;
        };

        class TimerText: Life_RscText {
            colorBackground[] = {0,0,0,0};
            idc = 38301;
            text = "";
            x = 0.0204688 * safezoneW + safezoneX;
            y = 0.2778 * safezoneH + safezoneY;
            w = 0.09125 * safezoneW;
            h = 0.055 * safezoneH;
        };
    };
};
