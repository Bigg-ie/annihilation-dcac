class CfgPatches {
    class DCAC_Campaign {
        requiredVersion = 2.10;
        requiredAddons[] = {"A3_Characters_F_BLUFOR", "A3_Characters_F_OPFOR", "A3_Air_F_Heli_Light_01", "A3_Map_Altis"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class DCAC {
        class Campaign {
            file = "\z\dcac\addons\campaign\functions";
            class newAltisFront {};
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
        class DCAC_Front {
            briefingName = "Annihilation - Altis campaign prototype";
            directory = "z\dcac\addons\campaign\missions\DCAC_Front.Altis";
        };
    };
};
