class CfgPatches {
    class DCAC_JTF_Equipment {
        requiredVersion = 2.10;
        requiredAddons[] = {"A3_Weapons_F_Mark"};
        units[] = {};
        weapons[] = {"DCAC_JTF_Laserdesignator"};
    };
};

class CfgWeapons {
    class Laserdesignator;

    class DCAC_JTF_Laserdesignator: Laserdesignator {
        author = "Annihilation contributors";
        displayName = "Laser Designator (JTF)";
        visionMode[] = {"Normal", "NVG", "TI"};
        thermalMode[] = {2};
    };
};
