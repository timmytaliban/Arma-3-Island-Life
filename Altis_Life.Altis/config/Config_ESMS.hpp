/*
    File: Config_ESMS.hpp

    Emergency Status Management System (ESMS): the server-wide state of roleplay,
    shown to everyone at the bottom right of the HUD (hover it with Y open for details).
    Declared / ended from the Police Menu, the admin menu and the Super Admin Menu
    ("Emergency Status"), checked on the server (life_server fn_esmsSet.sqf).

        minDuration  Seconds a declared state must last before it can be ended (900 = 15 minutes)
        copLevel     Police rank needed to declare / end one from the Police Menu
                     (the admin menus use the command's admin level, core\admin\fn_adminCommands.sqf)
        states[]     The states, in order (the first is the normal state, the others can be declared)

    Each state: name (stringtable key or text), colour (RGBA) and description (shown when hovered).
    The state goes back to the first one when the server restarts.
*/
class ESMS {
    minDuration = 900;
    copLevel = 1;
    states[] = { "normal", "minor", "major", "martial" };

    class normal {
        name = "STR_ESMS_Normal";
        colour[] = {1,1,1,1}; //White
        description = "STR_ESMS_Normal_Desc";
    };
    class minor {
        name = "STR_ESMS_Minor";
        colour[] = {1,0.9,0.2,1}; //Yellow
        description = "STR_ESMS_Minor_Desc";
    };
    class major {
        name = "STR_ESMS_Major";
        colour[] = {1,0.55,0.1,1}; //Orange
        description = "STR_ESMS_Major_Desc";
    };
    class martial {
        name = "STR_ESMS_Martial";
        colour[] = {1,0.2,0.2,1}; //Red
        description = "STR_ESMS_Martial_Desc";
    };
};
