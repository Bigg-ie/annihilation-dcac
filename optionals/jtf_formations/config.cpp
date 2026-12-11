#define JTF_MEMBER(NAME,TYPE,RANK,X,Y) class NAME { side = 1; vehicle = TYPE; rank = RANK; position[] = {X,Y,0}; }

class CfgPatches {
    class DCAC_JTF_Formations {
        requiredVersion = 2.10;
        requiredAddons[] = {
            "DCAC_JTF_Infantry",
            "rhsusf_c_m1a2",
            "RHS_US_A2Port_Armor",
            "rhsusf_c_stryker",
            "UK3CB_Factions_CW_US_B_LATE",
            "UK3CB_Factions_AAF_B"
        };
        units[] = {
            "DCAC_JTF_Army_Abrams",
            "DCAC_JTF_Army_Bradley",
            "DCAC_JTF_Army_StrykerICV",
            "DCAC_JTF_Marines_LAV25",
            "DCAC_JTF_Marines_AAV"
        };
        weapons[] = {};
    };
};

class CfgVehicles {
    class rhsusf_m1a2sep2wd_usarmy;
    class RHS_M2A3_BUSKI_wd;
    class rhsusf_stryker_m1126_m2_wd;
    class UK3CB_CW_US_B_LATE_LAV25;
    class UK3CB_AAF_B_AAV;

    class DCAC_JTF_Army_Abrams: rhsusf_m1a2sep2wd_usarmy {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_Bradley: RHS_M2A3_BUSKI_wd {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Army_StrykerICV: rhsusf_stryker_m1126_m2_wd {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Army";
        crew = "rhsusf_army_ocp_crewman";
        typicalCargo[] = {"DCAC_JTF_Army_Rifleman"};
    };

    class DCAC_JTF_Marines_LAV25: UK3CB_CW_US_B_LATE_LAV25 {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
    };

    class DCAC_JTF_Marines_AAV: UK3CB_AAF_B_AAV {
        scope = 2;
        scopeCurator = 2;
        faction = "DCAC_JTF_Marines";
        crew = "rhsusf_usmc_marpat_wd_crewman";
        typicalCargo[] = {"DCAC_JTF_Marines_Rifleman"};
    };
};

class CfgGroups {
    class West {
        class DCAC_JTF_Army {
            class Armored {
                name = "Armor";
                class DCAC_JTF_Army_TankSection {
                    name = "Army Abrams Section";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Abrams","CORPORAL",14,-14);
                };
            };

            class Mechanized {
                name = "Mechanized and Combined Arms";
                class DCAC_JTF_Army_BradleyTeam {
                    name = "Army Bradley Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Bradley","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_StrykerTeam {
                    name = "Army Stryker Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_StrykerICV","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Army_CombinedArmsTeam {
                    name = "Army Combined Arms Team";
                    side = 1;
                    faction = "DCAC_JTF_Army";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Army_Abrams","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Army_Bradley","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Army_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Army_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Army_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Army_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Army_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Army_Engineer","PRIVATE",3,-17);
                };
            };
        };

        class DCAC_JTF_Marines {
            class Armored {
                name = "Armor";
                class DCAC_JTF_Marines_LAVSection {
                    name = "Marine LAV-25 Section";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_LAV25","CORPORAL",14,-14);
                };
            };

            class Mechanized {
                name = "Mechanized and Combined Arms";
                class DCAC_JTF_Marines_AAVTeam {
                    name = "Marine Amphibious Infantry Team";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_AAV","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                };

                class DCAC_JTF_Marines_CombinedArmsTeam {
                    name = "Marine Combined Arms Team";
                    side = 1;
                    faction = "DCAC_JTF_Marines";
                    JTF_MEMBER(Unit0,"DCAC_JTF_Marines_LAV25","SERGEANT",0,0);
                    JTF_MEMBER(Unit1,"DCAC_JTF_Marines_AAV","CORPORAL",14,-14);
                    JTF_MEMBER(Unit2,"DCAC_JTF_Marines_Leader","CORPORAL",-3,-13);
                    JTF_MEMBER(Unit3,"DCAC_JTF_Marines_Grenadier","PRIVATE",0,-13);
                    JTF_MEMBER(Unit4,"DCAC_JTF_Marines_AutomaticRifleman","PRIVATE",3,-13);
                    JTF_MEMBER(Unit5,"DCAC_JTF_Marines_Rifleman","PRIVATE",-3,-17);
                    JTF_MEMBER(Unit6,"DCAC_JTF_Marines_Medic","PRIVATE",0,-17);
                    JTF_MEMBER(Unit7,"DCAC_JTF_Marines_Engineer","PRIVATE",3,-17);
                };
            };
        };
    };
};
