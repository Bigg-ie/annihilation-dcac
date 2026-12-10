class CfgPatches {
    class DCAC_StorageProbe {
        requiredVersion = 2.10;
        requiredAddons[] = {"DCAC_Campaign"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC_StorageProbe {
        class Dedicated {
            file = "\z\dcac\addons\storage_probe";
            class checkStorage {postInit = 1;};
        };
    };
};
