# Faction template and dependency inventory

Audited on 10 December 2026 for [#14](https://github.com/Bigg-ie/annihilation-dcac/issues/14). The production roster work is [#15](https://github.com/Bigg-ie/annihilation-dcac/issues/15) and [#16](https://github.com/Bigg-ie/annihilation-dcac/issues/16). Class availability, formation composition, initial theater stock, readiness and War Master preferences are separate inputs.

## Inputs

| Installed source | Registration and entry point | Audited PBO SHA-256 |
| --- | --- | --- |
| [Modern AFRF](https://steamcommunity.com/sharedfiles/filedetails/?id=3848876020), matched against the local `modern-afrf` source | `JMAF_AFRF_Inv`, `JMAF_AFRF_Occ` and the two AK-12 registrations. `Modern_AFRF.sqf` wraps the A3UE 12.4 native RHS AFRF template and overrides selected pools. | `jmaf_afrf.pbo` · `FFD94D0DAB1ED3B55AE62874334A0026200DD7B5CFAFDA7756604D0D2DEF165C` |
| [Modern PLA](https://steamcommunity.com/sharedfiles/filedetails/?id=3848882386), matched against the local `modern-pla` source | `JKS_PLA_Occ_Forest`, `JKS_PLA_Occ_Arid`, `JKS_PLA_Inv_Forest`, `JKS_PLA_Inv_Arid`. Woodland and arid entry points call `occupier.sqf` and `infantry.sqf`. | `jks_pla_occ.pbo` · `C9228BFA7FA386884A99D45A24E6DC6B56793AB9A10154484AA95ECBCBAADA81` |
| [U.S. SOF Rebel Faction](https://steamcommunity.com/sharedfiles/filedetails/?id=3849643152), installed template PBO credits Biggie | `RHS_USSOF_Arid`, `RHS_USSOF_Temperate`, `RHS_USSOF_Tropical`, `RHS_USSOF_Arctic`. The four registered climate scripts define rebel crew and arsenal pools. | `templates.pbo` · `4D2403369C7F9D776FA56B5A78952FA356A7399C6151A4CAA69973D3DF1BF6DD` |
| [RHS preset](https://steamcommunity.com/workshop/filedetails/?id=843425103) | CBA with RHSAFRF, RHSUSAF, RHSGREF and RHSSAF. Stock `CfgVehicles` and `CfgGroups` provide conventional formation and platform references. | Workshop IDs below |

## Roles and formations

| Roster | Infantry and specialist mapping | Formation source for Annihilation |
| --- | --- | --- |
| U.S. Army | `rhsusf_army_ucp_rifleman`, `rhsusf_army_ucp_teamleader`, `rhsusf_army_ucp_medic`, `rhsusf_army_ucp_engineer`. | WEST `rhs_faction_usarmy_wd` has `rhs_group_nato_usarmy_wd_infantry_squad` (9 members) and `rhs_group_nato_usarmy_wd_infantry_team` (4). Also provides support, weapons, AA and heavy AT teams. |
| U.S. Marine Corps | `rhsusf_usmc_marpat_wd_squadleader`, `rhsusf_usmc_marpat_wd_rifleman_m4`, `rhsusf_usmc_marpat_wd_autorifleman`. | WEST `rhs_faction_usmc_wd` has `rhs_group_nato_usmc_wd_infantry_squad` (13). Keep Marine roles and formations distinct from Army. Assign aircraft and logistics separately. |
| U.S. SOF | Generated leader, rifleman, medic, engineer, explosives specialist, grenadier, LAT, AT, AA, machine gunner, marksman, sniper, static crew, leader NPC and unarmed roles. Equipment examples include `Tier1_SR16_Carbine_Mod2_CTR_Black`, `Tier1_MK46_Mod1_Savit`, `Tier1_M110k1` and `RKSL_optic_PMII_525`. The sniper entry reuses the marksman template. | Create a campaign SOF team from selected role assignments. The A3UE rebel role table provides kits. #15 defines the player slots and team composition. |
| AFRF | Native A3UE police, militia, military, elite and SF pools, with crew, pilot and ancillary roles. Modern AFRF upgrades military-tier armor, helmets and weapons using the elite pool. Representative kit uses `rhs_weap_ak74mr`, `rhs_acc_1p87` and `rhs_30Rnd_545x39_7N10_AK`. | EAST `rhs_faction_msv` has `rhs_group_rus_msv_infantry_squad` (10), `rhs_group_rus_msv_infantry_emr_squad` (7) and `rhs_group_rus_msv_BTR80_squad` (6 infantry entries and a BTR). Apply authored overrides after selecting the composition. |
| PLA | The script defines 15 roles across each of four tiers, plus two police and five ancillary entries per registration. Source classes include `PLA_Soldier_F`, `PLA_Soldier_SL_F`, `PLA_Soldier_medic_F`, `PLA_Soldier_Engineer_F`, `PLA_Soldier_AT_HJ12`, `PLA_Soldier_CREW` and `PLAAF_pilot_heli`. Elite riflemen have `LZB_QBZ191`, `QMK152` and `30Rnd_580x42_Mag_F`. | Build campaign groups from roles and transport slots in #16. The A3UE source supplies loadout tiers and equipment pools. The local Modern PLA 0.2.2 validation applied all 67 generated entries per registration, including medic and crew or pilot entries, on a dedicated server. |

The RHS group names describe concrete Arma formation references. Resolve the group under its faction and category before use because some names occur in multiple categories. The audited SOF and PLA tables primarily generate individual roles. Saving a role pool alone does not define an Annihilation group. Resolve each role, crew seat and vehicle explicitly when implementing the production group.

## Game capability crosswalk

| Capability | U.S. joint baseline and SOF | AFRF | PLA |
| --- | --- | --- | --- |
| Armor and protected mobility | `rhsusf_m1a2sep1wd_usarmy` tank, `RHS_M2A3_BUSKI_wd` IFV. SOF light mobility uses `rhsusf_mrzr4_d`, armed GMV variants and `rhsusf_m1239_socom_d`. | `rhs_t90am_tv`, `rhs_t14_tv` tanks, `rhs_bmp3m_msv` APC pool, `rhs_bmp3mera_msv`, `rhs_t15_tv` IFV pool and `rhs_bmd4m_vdv` airborne pool. | `VME_PLA_ZTZ96A`, `VME_PLA_ZTZ99A` tanks, `VME_PLA_ZBL09` APC, `VME_PLA_ZBD04` IFV, `VME_PLA_ZBD03` airborne and `VME_PLAN_ZBD05` amphibious. |
| Logistics and medical | SOF references FMTV transport and fuel, ammo and repair variants. Its `vehiclesMedical` pool is empty. Define conventional medical transport and recovery crews separately in #15. | Native transport, cargo, ammo, fuel, repair and medical pools. Examples include `rhs_kamaz5350_flatbed_msv`, `RHS_Ural_Fuel_MSV_01` and `rhs_gaz66_ap2_msv`. | `VME_PLA_SX2190` family covers ground logistics and `VME_PLA_EQ2050_MED` covers medical transport. |
| Air mobility and air support | `RHS_UH60M`, `RHS_MELB_MH6M`, `RHS_MELB_AH6M`, `RHS_AH64D_wd` and `RHS_A10` resolve in the RHS preset. SOF adds optional aircraft and support packs listed below. | Mi-8 lift, Ka-52 and Mi-28 attack, Su-25 CAS, `rhs_mig29sm_vvs` and `RHS_T50_vvs_generic_ext` interceptors. The transport-plane pool is empty. | `VME_Z20` and `PLA_Z18` lift, `VME_WZ10` attack, `VME_PLA_J16` CAS and `VME_PLA_Y9` airlift. The source interceptor pool weights `VME_PLA_J10B` and `VME_PLA_J20` 9 to 1. Treat that as template selection behavior, separate from campaign allocations. |
| Reconnaissance and maritime | SOF `rhsusf_mkvsoc` boat and optional `USAF_MQ9`. The latter belongs to the aviation inventory and can have its own ISR and strike qualifications. | Native portable UAV and boat pools. Review crew side on inherited boats before accepting them in the playable roster. | `vme_CH4B`, `PLA_UAV_01` and `vme_PLAN_Zodiac`. One Zodiac class serves both template boat pools. Verify armament before assigning an armed-maritime capability. |
| Indirect fire and air defense | RHS M252 (81 mm) is the baseline mortar. Global Mobilization M120 (120 mm) is an optional, primarily AI-crewed JTF asset. SOF statics include `RHS_Stinger_AA_Pod_D`, `B_SAM_System_03_F` and `B_Radar_System_01_F`. Optional C-RAM and radar sources are below. | `rhs_2s3_tv` artillery, `rhs_zsu234_aa` mobile AA, optional `UK3CB_CW_SOV_O_LATE_2S6M_Tunguska`. The native radar and SAM field entries are empty. | `VME_PLA_PLZ05`, `VME_PLA_Type87Mortar`, `VME_PLA_HQ7` and `vme_PLA_DK9`. Separate radar and SAM field entries are empty. |

Treat each listed capability as a mapping candidate. Check magazines, crew compatibility, passenger capacity and in-mission behavior before assigning it to a production service. Carrier air, strategic airlift, dedicated recovery packages and campaign start quantities still need explicit theater definitions. A fighter entry grants no additional readiness, personnel or starting aircraft.

## Preset and dependency boundaries

- **RHS starting preset.** RHSAFRF `843425103`, RHSUSAF `843577117`, RHSGREF `843593391`, RHSSAF `843632231` and CBA `450814997` form the tested starting preset. The inherited AFRF and PLA A3UE template gates include all four RHS packs. This is a supported combination and the minimum possible pack set for a future DCAC roster can be established per selected class.
- **Standard JTF vehicle supplement.** Add [3CB Factions](https://steamcommunity.com/sharedfiles/filedetails/?id=1673456286) (`1673456286`) to the RHS and CBA preset. The [JTF vehicle roster](us-jtf-vehicle-roster.md) records its verified Osprey, AAVP-7A1, LAV-25 and MTVR entries from an isolated load with ACE and without CUP.
- **PLA.** VME PLA `1562282342` and LZB PLA `2364111939` are required for the audited Modern PLA roster. Respect its woodland versus arid gear and public-class fallback for desert vehicle variants. ACE `463939057` was used in the audit and in the prior PLA medic test. A DCAC profile without ACE needs a tested vanilla medic kit.
- **AFRF.** NIArms AK Rifles `667352839` and Core `667454606` are needed for the explicit AK-12 variant. 3CB Factions `1673456286` supplies the optional Tunguska. The RHS AFRF variant has a working AA class without it.
- **SOF kit as authored.** The faction config explicitly gates on RHSUSAF, 3CB Factions, Tier One Weapons `2268351256` and RKSL Attachments `1661066023`. The authored data also uses `ACE_Altimeter`, an RHSGREF truck and a 3CB BAF Equipment laser designator. 3CB BAF Vehicles `893349825` supplies the Land Rover entries. BAF Equipment `893328083` and Weapons `893339590` were included in the expanded preset. TFAR radio items are conditional in the source. Provide RHS-first or vanilla substitutes where a DCAC kit should work without the extra equipment packs.
- **Optional joint aviation and base equipment.** The expanded load resolves the Firewill F-22 `1114015070`, F-15 `582478120` and A-10 `787892271` with FIR AWS `366425329`, the MQ-9 with USAF Main `2397360831` and Utility `2397376046`, the MH-47G with Task Force 373 `2993751324`, and the conditional LAV-AD with `3819773621`. The final pass also resolved classes from Drongos Artillery (`1675485070`) for `DRA_CRAM_01` and `DRA_Radar_01_F`, and SOAR MH60 (`3039710638`) with SOAR MH60 Fix (`3770440991`) for `SOAR_MH60L_DAP_RTD`. Assign this content at theater level when selected. Keep DLC conditions for kit variants.
- **A3UE audit harness.** Antistasi Ultimate `3020755032` and the three template PBOs were used to inspect the source context. DCAC can implement independent role and capability data with class references. The A3UE loader, rebel economy and announcement code do not need to ship with DCAC.

### JTF manned fixed-wing roster

The JTF roster includes the A-10C, F-15E, F-15EX, F-16C, F-22, F-35B, F/A-18E, and F/A-18F. The F-15E and F-15EX are distinct entries, as are the F/A-18E and F/A-18F. The Marine Corps aviation roster uses Firewill’s F-35B. The inventory has confirmed Firewill classes for the A-10C, F-15EX, and F-22. Issue #15 will verify exact-variant classes and eligible fallbacks for the remaining entries. Record any missing variant as a roster gap.

### Firewill aircraft preference

For each U.S. aircraft with a Firewill equivalent, select the Firewill class when FIR AWS and the matching aircraft pack are loaded and the aircraft class resolves. Use Firewill's AWS pylon editor for those aircraft. If any requirement is missing, keep the RHS class for that aircraft slot. Detect support per airframe so a partial installation can use both providers.

The first mapped replacement is `RHS_A10` → `FIR_A10C_Blank`. The audit also resolved `FIR_F15EX_Blank` and `FIR_F22_Blank3`. Those map to the F-15EX and F-22 slots. Keep provider selection separate from aircraft counts and role assignments so a substitution cannot add a second aircraft to the roster.

### JTF mortar selection

Use the RHS M252 as the baseline and fallback. When the optional Global Mobilization profile is enabled and its static M120 class resolves, make the 120 mm M120 available to AI mortar crews. Do not require the DLC for the baseline campaign or assign players to premium gunner seats by default.

Players without Global Mobilization can use its free Compatibility Data to join a campaign using GM assets. Plan on DLC ownership for direct operation of the M120. Issue #15 will verify the AI can crew and fire the M120 on the dedicated server, the M252 remains usable without GM, and the optional preset works for a joining non-owner with Compatibility Data. [Global Mobilization 1.6](https://dev.arma3.com/post/oprep-global-mobilization-update-16) · [Compatibility Data and restrictions](https://community.bistudio.com/wiki/Global_Mobilization)

## Distribution decision

Ship DCAC-authored roster data and reference classes from installed providers. The implementation scope supported by this audit is class identifiers, independently authored compositions and capability mappings. All third-party PBOs, meshes, textures, sounds, model changes and copied loadout scripts remain with their original distributions unless separately cleared.

| Source | Permission recorded |
| --- | --- |
| RHS | The official Workshop listing prohibits RHS content reuploads. The installed RHS README distinguishes its general CC BY-NC-ND terms and named APL-SA archives. Keep the Workshop packs external. [RHSAFRF listing](https://steamcommunity.com/workshop/filedetails/?id=843425103) |
| A3UE | Its upstream license includes MIT terms for the named Antistasi projects with notice retention, plus other components listed separately. Establish the provenance and applicable notice of any specific reused script. [Upstream license](https://github.com/Antistasi-Ultimate-Community/A3-Antistasi-Ultimate/blob/unstable/LICENSE) |
| Modern AFRF, Modern PLA and U.S. SOF | Local source and installed registrations establish the audited content. Workshop publication and a config author field by themselves establish no separate redistribution grant. Verify ownership of the specific source before copying it, including inherited A3UE code. |
| Tier One Weapons | The listing restricts asset reuse and reuploads without written permission. Inventory the identifiers and keep assets external. Use RHS alternatives for the baseline DCAC kit. [Author's terms](https://steamcommunity.com/workshop/filedetails/?id=2268351256) |
| VME, LZB, 3CB, RKSL, NIArms and supplemental providers | Keep the Workshop dependencies external. This audit grants no permission to repackage their assets. Source redistribution permission was not established for the identified assets. [VME](https://steamcommunity.com/workshop/filedetails/?id=1562282342) · [LZB](https://steamcommunity.com/workshop/filedetails/?id=2364111939) · [3CB](https://steamcommunity.com/workshop/filedetails/?id=1673456286) · [RKSL](https://steamcommunity.com/workshop/filedetails/?id=1661066023) |

## Follow-up verification

A focused Windows dedicated-server probe with RHS, ACE and the listed aviation providers reported `[DCAC INV DONE] checked=16 missing=1` at 15:25:54 in `gap-expanded-cf412b/arma3server_x64_2026-12-10_15-25-47.rpt`. The only missing class was the old unarmed M1239 Deploy reference. These checks establish config availability. Spawning, live firing, and AWS pylon editing remain in-game acceptance tests.

| Entry | Roster mapping and remaining test |
| --- | --- |
| M1239 SOCOM MRAP | Use the standard unarmed `rhsusf_m1239_socom_d` for the unarmed transport slot. The armed M2 and Mk 19 Deploy variants are available in their existing roles. |
| M252 81 mm smoke | Use `8Rnd_82mm_Mo_Smoke_white`. The RHS M252 weapon config explicitly lists this vanilla magazine with RHS and ACE loaded. Keep `rhs_12Rnd_m821_HE` for HE. Verify firing and the smoke effect in-game. |
| A-10C, F-15E, F-15EX, F-22 | Verified `FIR_A10C_Blank`, `FIR_F15E_Blank`, `FIR_F15EX_Blank`, and `FIR_F22_Blank3`. |
| F/A-18E and F/A-18F | Both variants resolve from the installed Firewill Super Hornet pack (`1600297734`): `FIR_FA18E` and `FIR_FA18F_Blank`. The addon declares FIR AWS. |
| F-35B | Use Firewill `FIR_F35B_Standard` with FIR AWS for Marine Corps aviation. The class resolved in the dedicated-server probe. |
| F-16C | Use Firewill `FIR_F16C` from the installed F-16 Fighting Falcon pack (`366423278`) with FIR AWS. The class resolved in the dedicated-server probe. |
| M224 60 mm | The ACE Workshop candidate was absent from the installed preset. Keep it optional pending assembly, firing and AI crew checks with the intended ACE settings. [M224 candidate](https://steamcommunity.com/workshop/filedetails/?id=2472780935) |

## Dedicated-server evidence

The local Windows Arma 3 dedicated executable ran a disposable loopback preStart probe with separate profiles. Each run checked 401 roster, pool and class combinations, including direct vehicle pools, sampled weapons and magazines, template patch gates and base formation presence. RHS group paths and their unit entries were printed separately. Counts include repeated references across the four SOF climates and deliberately absent optional packs. The probe checked config resolution and public vehicle scope. Spawn behavior, generated SOF/AFRF loadouts, multiplayer locality and aircraft handling remain acceptance checks for the production rosters.

| Isolated preset | RPT | Result |
| --- | --- | --- |
| RHS and CBA | `rhs-a447cb/arma3server_x64_2026-12-10_14-48-25.rpt` | All 123 stock RHS and native AFRF checks resolved. The base AFRF also resolved every directly tested Modern AFRF override that relies on RHS. |
| Authored template baseline | `baseline-ef0a60/arma3server_x64_2026-12-10_14-48-33.rpt` | All 15 patch gates and all 47 sampled PLA checks resolved. Out-of-preset SOF classes exposed the implicit dependencies above. |
| Expanded and corrected probe | `expanded-bf3779/arma3server_x64_2026-12-10_14-50-24.rpt` | `[DCAC INV DONE] checked=401 missing=8` at 14:51:03 on Arma 3 2.22.154089. Four climate scripts each reference the same two missing identifiers. |

The final expanded run still reports `rhsusf_m1239_Deploy_socom_d` and `rhs_12Rnd_m821_ILLUM` as missing. The standard `rhsusf_m1239_socom_d` and `rhs_12Rnd_m821_HE` resolve. The follow-up above verifies the standard vehicle and identifies the compatible smoke magazine. The source places the missing illumination-named class in its smoke pool. The final probe checks both mortar references under `CfgMagazines`. Earlier exploratory passes treated those two keys as vehicle pools, so their aggregate missing totals are excluded from the comparison.

Logs are under the local `annihilation-smoke-runs/faction-inventory-20261210` directory. The production follow-up should verify a representative instance of each role, group and asset with the selected server preset, then exercise unsupported optional packs and the fallback roster. That work belongs in #15 and #16.

