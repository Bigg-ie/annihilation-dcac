class CfgPatches {
    class DCAC_Campaign {
        requiredVersion = 2.10;
        requiredAddons[] = {"A3_Characters_F_BLUFOR", "A3_Characters_F_OPFOR", "A3_Air_F_Heli_Light_01", "A3_Map_Altis", "A3_Map_Stratis"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC {
        class Campaign {
            file = "\z\dcac\addons\campaign\functions";
            class newAltisFront {};
            class newFront {};
            class terrainLayout {};
            class climateSample {};
            class climateVote {};
            class scanTerrainClimate {};
            class initFrontServer {};
            class scheduleMove {};
            class queueArrival {};
            class districtBudget {};
            class applyDistrictOrder {};
            class advanceCampaign {};
            class startWarMasters {};
            class reviewSide {};
            class initDistricts {};
            class districtReport {};
            class recordClaim {};
            class selectDistrictPlan {};
            class reviewDistricts {};
            class initSupport {};
            class reviewSupport {};
            class supportReport {};
            class supportBelief {};
            class tickFront {};
            class commandOrder {};
            class jtfTeams {};
            class materializeJTF {};
            class snapshotJTF {};
            class updateJTF {};
            class validateJTF {};
            class formationTrack {};
            class commandSnapshot {};
            class requestCommand {};
            class showCommand {};
            class advanceEngagement {};
            class recordEngagementLoss {};
            class materializeEngagement {};
            class retireEngagement {};
            class updateEngagement {};
            class copyCampaignData {};
            class validateCampaign {};
            class loadCampaignSlot {};
            class saveCampaignSlot {};
            class sampleCampaign {};
        };
    };
};

class CfgMissions {
    class MPMissions {
        class DCAC_Stratis {
            briefingName = "Annihilation - Stratis campaign prototype";
            directory = "z\dcac\addons\campaign\missions\DCAC_Stratis.Stratis";
        };
        class DCAC_Front {
            briefingName = "Annihilation - Altis campaign prototype";
            directory = "z\dcac\addons\campaign\missions\DCAC_Front.Altis";
        };
    };
};
