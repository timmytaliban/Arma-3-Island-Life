/*
*    class:
*        variable = Variable Name
*        displayName = License Name
*        price = License Price
*        illegal = Illegal License
*        side = side indicator
*/
class Licenses {
//Civilian Licenses
    class driver {
        variable = "driver";
        displayName = "STR_License_Driver";
        price = 500;
        illegal = false;
        side = "civ";
    };

    class trucking {
        variable = "trucking";
        displayName = "STR_License_Truck";
        price = 20000;
        illegal = false;
        side = "civ";
    };

    class pilot {
        variable = "pilot";
        displayName = "STR_License_Pilot";
        price = 25000;
        illegal = false;
        side = "civ";
    };

    class boat {
        variable = "boat";
        displayName = "STR_License_Boat";
        price = 1000;
        illegal = false;
        side = "civ";
    };

    class gun {
        variable = "gun";
        displayName = "STR_License_Firearm_Regular";
        price = 10000;
        illegal = false;
        side = "civ";
    };

    class gun1 {
        variable = "gun1";
        displayName = "STR_License_Firearm_Assault";
        price = 10000;
        illegal = false;
        side = "civ";
    };

    class gun2 {
        variable = "gun2";
        displayName = "STR_License_Firearm_Special";
        price = 10000;
        illegal = false;
        side = "civ";
    };

    class dive {
        variable = "dive";
        displayName = "STR_License_Diving";
        price = 2000;
        illegal = false;
        side = "civ";
    };

    class home {
        variable = "home";
        displayName = "STR_License_Home";
        price = 75000;
        illegal = false;
        side = "civ";
    };

    //Processing Licenses
    class oil {
        variable = "oil";
        displayName = "STR_License_Oil";
        price = 10000;
        illegal = false;
        side = "civ";
    };

    class diamond {
        variable = "diamond";
        displayName = "STR_License_Diamond";
        price = 35000;
        illegal = false;
        side = "civ";
    };

    class salt {
        variable = "salt";
        displayName = "STR_License_Salt";
        price = 12000;
        illegal = false;
        side = "civ";
    };

    class sand {
        variable = "sand";
        displayName = "STR_License_Sand";
        price = 14500;
        illegal = false;
        side = "civ";
    };

    class iron {
        variable = "iron";
        displayName = "STR_License_Iron";
        price = 9500;
        illegal = false;
        side = "civ";
    };

    class copper {
        variable = "copper";
        displayName = "STR_License_Copper";
        price = 8000;
        illegal = false;
        side = "civ";
    };

    class cement {
        variable = "cement";
        displayName = "STR_License_Cement";
        price = 6500;
        illegal = false;
        side = "civ";
    };

    class medmarijuana {
        variable = "medmarijuana";
        displayName = "STR_License_Medmarijuana";
        price = 15000;
        illegal = false;
        side = "civ";
    };

//Illegal Licenses
    class cocaine {
        variable = "cocaine";
        displayName = "STR_License_Cocaine";
        price = 30000;
        illegal = true;
        side = "civ";
    };

    class heroin {
        variable = "heroin";
        displayName = "STR_License_Heroin";
        price = 25000;
        illegal = true;
        side = "civ";
    };

    class marijuana {
        variable = "marijuana";
        displayName = "STR_License_Marijuana";
        price = 19500;
        illegal = true;
        side = "civ";
    };

    class rebel {
        variable = "rebel";
        displayName = "STR_License_Rebel";
        price = 75000;
        illegal = true;
        side = "civ";
    };

    class hotel {
        variable = "hotel";
        displayName = "STR_License_Continental";
        price = 250000;
        illegal = true;
        side = "civ";
    };

//Cop Licenses
    class rookie {
        variable = "rookie";
        displayName = "STR_License_Police_Rookie";
        price = 5000;
        illegal = false;
        side = "cop";
    };

    class patrol {
        variable = "patrol";
        displayName = "STR_License_Police_Patrol";
        price = 50000;
        illegal = false;
        side = "cop";
    };

    class hwp {
        variable = "hwp";
        displayName = "STR_License_Police_HWP";
        price = 100000;
        illegal = false;
        side = "cop";
    };

    class vice {
        variable = "vice";
        displayName = "STR_License_Police_VICE";
        price = 150000;
        illegal = false;
        side = "cop";
    };

    class swat {
        variable = "swat";
        displayName = "STR_License_Police_SWAT";
        price = 250000;
        illegal = false;
        side = "cop";
    };

    class cAir {
        variable = "cAir";
        displayName = "STR_License_Pilot";
        price = 200000;
        illegal = false;
        side = "cop";
    };

    class cg {
        variable = "cg";
        displayName = "STR_License_CG";
        price = 100000;
        illegal = false;
        side = "cop";
    };

    class oga {
        variable = "oga";
        displayName = "STR_License_Police_Special";
        price = 500000;
        illegal = false;
        side = "cop";
    };

//Medic Licenses
    class mBase {
        variable = "mBase";
        displayName = "STR_License_Med_Basic";
        price = 5000;
        illegal = false;
        side = "med";
    };

    class fBase {
        variable = "fBase";
        displayName = "STR_License_FD_Basic";
        price = 15000;
        illegal = false;
        side = "med";
    };

    class mAdv {
        variable = "mAdv";
        displayName = "STR_License_Med_Adv";
        price = 100000;
        illegal = false;
        side = "med";
    };

    class fAdv {
        variable = "fAdv";
        displayName = "STR_License_FD_Adv";
        price = 100000;
        illegal = false;
        side = "med";
    };

    class mAir {
        variable = "mAir";
        displayName = "STR_License_Emergency_Pilot";
        price = 125000;
        illegal = false;
        side = "med";
    };
};
