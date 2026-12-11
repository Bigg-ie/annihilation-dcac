# U.S. JTF vehicle roster

This first roster pass expands the conventional joint task force beyond the A3UE SOF source. It covers the platforms a campaign can draw from. The theater decides starting quantities, crews, readiness and deployment locations. Alternate skins, loadouts and provider substitutions use the same campaign slot.

## Standard JTF mod list

Use CBA, the four RHS packs, and [3CB Factions](https://steamcommunity.com/sharedfiles/filedetails/?id=1673456286) (`1673456286`). ACE is part of the tested preset. 3CB Factions provides the Osprey, AAVP-7A1, LAV-25 family, and MTVR family. Keep the Firewill AWS and airframe dependencies for the approved aviation roster. CUP remains outside the standard preset.

## Theater vehicle finishes and clothing

Use woodland or the provider's olive-green temperate finish across the JTF arsenal on temperate maps. On arid maps, select the matching desert or tan variant. Keep these variants in the same platform slot and preserve crew and infantry roles. Apply the rule to each newly fielded class where the provider supplies a suitable finish. Record a missing finish as a roster gap.

Army infantry use OCP in both climates, and Army armor retains OCP crews. The Marine roster keeps its existing MARPAT infantry and crews. Vehicle finishes are selected separately from infantry and crew templates.

| Fielded platform | Temperate | Arid |
| --- | --- | --- |
| M1A2 SEP v2 Abrams | RHS `rhsusf_m1a2sep2wd_usarmy` | RHS `rhsusf_m1a2sep2d_usarmy` |
| M2A3 BUSK I Bradley | RHS `RHS_M2A3_BUSKI_wd` | RHS `RHS_M2A3_BUSKI` |
| M1126 Stryker ICV | RHS `rhsusf_stryker_m1126_m2_wd`, Olive | RHS `rhsusf_stryker_m1126_m2_d`, Tan |
| LAV-25 | 3CB `UK3CB_B_LAV25_US_WDL` | 3CB `UK3CB_B_LAV25_US_DES` |
| AAVP-7A1 | 3CB `UK3CB_B_AAV_US_WDL` | 3CB `UK3CB_B_AAV_US_DES` |

[PR #50](https://github.com/Bigg-ie/annihilation-dcac/pull/50) implements the climate pairs for these platforms and their formations. The remaining inventory below lists candidates pending climate and gameplay validation.

## Army and joint ground fleet

| Function | Platform | Baseline class or provider |
| --- | --- | --- |
| Main battle tank | M1A2 SEP v2 Abrams | RHS `rhsusf_m1a2sep2wd_usarmy` |
| Mechanized infantry | M2A3 Bradley BUSK I | RHS `RHS_M2A3_BUSKI_wd` |
| Wheeled infantry and variants | M1126 Stryker ICV, M1127 RV reconnaissance, M1132 ESV engineer, M1134 ATGM | RHS `rhsusf_stryker_m1126_m2_wd`, `rhsusf_stryker_m1127_m2_wd`, `rhsusf_stryker_m1132_m2_wd`, `rhsusf_stryker_m1134_wd`. Keep engineer functions gated on in-game checks. |
| Protected utility | M1240A1 M-ATV, unarmed and M2 CROWS; M1117 ASV | RHS `rhsusf_m1240a1_usarmy_wd`, `rhsusf_m1240a1_m2crows_usarmy_wd`, `rhsusf_M1117_D` |
| Utility transport | M1097A2 HMMWV | RHS `rhsusf_m998_w_2dr` |
| Medium transport and cargo | M1078 LMTV and M1083 FMTV flatbed | RHS `rhsusf_M1078A1P2_B_WD_fmtv_usarmy`, `rhsusf_M1083A1P2_B_WD_flatbed_fmtv_usarmy` |
| Heavy transport and sustainment | M977A4 HEMTT cargo, ammunition and repair; M978A4 HEMTT fuel | RHS `rhsusf_M977A4_usarmy_wd`, `rhsusf_M977A4_AMMO_usarmy_wd`, `rhsusf_M977A4_REPAIR_usarmy_wd`, `rhsusf_M978A4_usarmy_wd` |
| Ground medical transport | M1085 medical FMTV and M113A3 armored ambulance | RHS `rhsusf_M1085A1P2_B_WD_Medical_fmtv_usarmy`, `rhsusf_m113_usarmy_medical` |
| Indirect fire | M109A6 Paladin, M142 HIMARS and M252 81 mm mortar | RHS `rhsusf_m109_usarmy`, `rhsusf_M142_usarmy_WD`, `RHS_M252_WD`. The optional GM M120 remains primarily AI-crewed. M224 eligibility depends on the RHS damage test in #15. |
| Short-range and site air defense | M6A2 Linebacker, Stinger pod, base-game SAM/radar and autonomous AAA | RHS `RHS_M6_wd`, `RHS_Stinger_AA_Pod_D`; base game `B_SAM_System_03_F`, `B_Radar_System_01_F`, `B_AAA_System_01_F`. The latter are in-game substitutes. Drongos Artillery provides the optional `DRA_CRAM_01` class from the earlier probe. An exact Patriot remains a provider gap. Test placement and engagement clearance for both roles. |

## Marine ground and amphibious fleet

Use RHS for the Marine M-ATV and HIMARS. RHS also contains an M1A1 FEP Abrams class (`rhsusf_m1a1fep_wd`), available for scenarios that call for that variant. Use 3CB Factions for the additional vehicles below. Where a source vehicle is configured for the AAF or Cold War U.S. faction, use the JTF’s Marine crew and select suitable markings before the platform enters service.

| Function | Platform | Class or provider |
| --- | --- | --- |
| Protected mobility | M1240A1 M-ATV, unarmed and M2 | RHS `rhsusf_m1240a1_usmc_wd`, `rhsusf_m1240a1_m2_usmc_wd` |
| Rocket artillery | M142 HIMARS | RHS `rhsusf_M142_usmc_WD` |
| Light armor and command | LAV-25 and LAV command variant | 3CB `UK3CB_B_LAV25_US_WDL` and `UK3CB_B_LAV25_US_DES`; command candidate `UK3CB_CW_US_B_LATE_LAV25_HQ` |
| Amphibious personnel transport | AAVP-7A1 | 3CB `UK3CB_B_AAV_US_WDL` and `UK3CB_B_AAV_US_DES`. Verify AI water entry, shore exit and crew positions. |
| Marine sustainment | MTVR cargo, ammo, fuel, repair and recovery | 3CB `UK3CB_AAF_B_MTVR_Closed`, `UK3CB_AAF_B_MTVR_Reammo`, `UK3CB_AAF_B_MTVR_Refuel`, `UK3CB_AAF_B_MTVR_Repair`, `UK3CB_AAF_B_MTVR_Recovery`. Validate the recovery feature before assigning its campaign service. |
| Mobile air defense | LAV-AD | Prefer the installed [MDE LAV-AD](https://steamcommunity.com/sharedfiles/filedetails/?id=3819773621) when loaded. Its public class `LAVAD_B_LAV_AD` resolved in the dedicated-server probe. |

An exact ACV remains a provider gap. The MTVR recovery candidate fills the roster slot pending functional verification.

## Aviation

| Function | Platform | Class or provider |
| --- | --- | --- |
| Army attack | AH-64D Apache | RHS `RHS_AH64D_wd` |
| Army utility and medevac | UH-60M Black Hawk and UH-60M MEV | RHS `RHS_UH60M`, `RHS_UH60M_MEV2` |
| Army heavy lift | CH-47F Chinook | RHS `RHS_CH_47F`, `RHS_CH_47F_cargo` |
| Marine attack and utility | AH-1Z Viper and UH-1Y Venom | RHS `RHS_AH1Z`, `RHS_UH1Y` |
| Marine heavy lift and tiltrotor | CH-53E Super Stallion and V-22 Osprey | RHS `rhsusf_CH53E_USMC`; 3CB `UK3CB_AAF_B_Osprey_G` (grey) and `UK3CB_AAF_B_Osprey_VIV_Transport` (vehicle cargo candidate) |
| SOF rotary wing | MH-6M and AH-6M Little Bird; optional MH-47G and MH-60L DAP | RHS `RHS_MELB_MH6M`, `RHS_MELB_AH6M`; TF373 `TF373_SOAR_MH47G_EasyActions`; SOAR MH60 with Fix `SOAR_MH60L_DAP_RTD` |
| Tactical and strategic airlift | C-130J Hercules and C-17 Globemaster III | RHS `RHS_C130J`, `RHS_C130J_Cargo`; optional USAF Utility `USAF_C130J`, `USAF_C17` |
| Tanker and remotely piloted aircraft | KC-135, MQ-9 Reaper and RQ-4A Global Hawk | Optional USAF Utility `usaf_kc135`, `USAF_MQ9`, `USAF_RQ4A`. Verify refueling and sensor behavior before enabling those services. |
| Air Force gunship | AC-130U Spooky II | Optional [USAF AC-130 Beta](https://steamcommunity.com/workshop/filedetails/?id=2226368165) (`2226368165`) with USAF Main (`2397360831`) and CBA. `USAF_AC130U` is a candidate for on-call close air support with an AI pilot and a player gunner who boards at the airbase and stays for the sortie. Verify crew stations, AI flight, and return to base before enabling it. Sortie boarding and disembarkation belong to [#27](https://github.com/Bigg-ie/annihilation-dcac/issues/27). |
| Air Force manned fixed wing | A-10C, F-15E, F-15EX, F-16C and F-22 | Firewill `FIR_A10C_Blank`, `FIR_F15E_Blank`, `FIR_F15EX_Blank`, `FIR_F16C`, `FIR_F22_Blank3` |
| Marine and Navy manned fixed wing | Marine F-35B; Navy F/A-18E and F/A-18F | Firewill `FIR_F35B_Standard`, `FIR_FA18E`, `FIR_FA18F_Blank` |

Apply the agreed FIR AWS preference per airframe. Use an available RHS equivalent when one has been approved for that slot. An A-10A is a different variant from the selected A-10C and needs an explicit fallback label. EA-18G Growler remains a config-discovered candidate outside the approved fixed-wing list. The AC-130U is an optional gunship candidate with its own provider and in-mission acceptance checks.

## SOF ground and maritime fleet

| Function | Platform | Class or provider |
| --- | --- | --- |
| Light SOF mobility | MRZR 4, M1165 GMV, unarmed M1239 SOCOM MRAP | RHS `rhsusf_mrzr4_d`, `rhsusf_m1165a1_gmv_m134d_m240_socom_d`, `rhsusf_m1239_socom_d` |
| Boats and small landing craft | Mk V SOC and utility rubber boat | RHS `rhsusf_mkvsoc`; base game `B_Boat_Transport_01_F` |
| Amphibious support | LCU 1600 and Wasp-class LHD | Optional CUP `CUP_B_LCU1600_USMC`, `CUP_B_LHD_WASP_USMC_Empty`. Test embarked cargo and deck interactions before granting a sea transport service. |
| Offshore sites | USS Freedom and USS Liberty | Base game `Land_Carrier_01_base_F`, `Land_Destroyer_01_base_F`. Both are static ship assets. Campaign carrier movement and damage belong to #47. |

## CUP compatibility requirement

CUP vehicles in this inventory are candidates for an opt-in pack. The RHS baseline can run without CUP. Before adding a CUP vehicle, patch that class in a separate Annihilation compatibility addon that loads after RHS and CUP. Tune its in-game armor and hitpoint response against comparable RHS vehicles. For armed vehicles, also check their ammunition effects on RHS targets.

Require dedicated-server tests with the intended RHS, CUP and ACE preset before enabling a patched class. Check hull and relevant subsystem damage, disable and destruction behavior, and that the patch leaves stock RHS classes unaffected. Check that the baseline still starts when CUP and the compatibility addon are absent. The 66-class probe established class availability and public scope only.

## Verification and remaining gates

The isolated Windows server loaded RHS with ACE and the optional CUP, USAF, SOAR and LAV-AD providers for the vehicle probe. Separate testing already verified the selected Firewill class names. Config resolution establishes availability and public scope. Ship placement, AI unit movement, transport and service behavior, pylon editing, procurement, locality and save/reload require their own tests on the implemented roster.

The original probe found that the RHS Mk23 MTVR is hidden (`scope = 0`) and the CUP LCAC is restricted in the editor (`scope = 1`). The standard roster now uses the 3CB MTVR. The CUP LCU 1600 remains an experimental landing craft candidate subject to the CUP compatibility requirement. Start quantities and optional pack choices remain scenario decisions.

The exploratory CUP-inclusive probe reported `15:41:03 "[DCAC INV DONE] checked=66 missing=0"` in `jtf-expanded-655238/arma3server_x64_2026-12-10_15-40-52.rpt`. All 66 checked classes reported public scope. The probe is config evidence. It did not spawn or operate the vehicles.

The follow-up server loaded CBA, the four RHS packs, ACE and 3CB Factions. At 15:55:22, the RPT confirmed all 13 sampled 3CB vehicle classes at public scope and both 3CB provider patches loaded. The only two absent entries were the deliberately unloaded CUP AAV and MV-22 patch checks. Exact summary `[DCAC INV DONE] checked=17 missing=2`. RPT `jtf-3cb-expanded-caa8b3/arma3server_x64_2026-12-10_15-54-49.rpt`.

A separate AC-130U config probe confirmed `USAF_AC130U` at public scope with CBA, RHS, ACE, USAF Main and USAF AC-130 Beta loaded. The server reported `16:02:26 "[DCAC INV DONE] checked=4 missing=0"` in `jtf-ac130-expanded-772bc0/arma3server_x64_2026-12-10_16-02-19.rpt`.