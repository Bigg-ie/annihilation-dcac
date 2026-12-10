# POI discovery from Arma terrain assets

Research for [#11](https://github.com/Bigg-ie/annihilation-dcac/issues/11). The proposed outputs are authoring candidates. The campaign continues to load the reviewed scenario catalog.

## Criteria for listing a supported terrain

- Use verified full model paths or config classes for automatic candidate labels. Apply terrain-specific overrides where the same structure serves a different role. Broad keyword hits can feed an unclassified review list.
- Track which pack versions and rule families have been checked. A published Workshop dependency establishes where to look for assets. Map-specific models and asset packs bundled inside a terrain can also qualify after their models are identified.
- Before listing a terrain as supported, compare the candidate output with a map survey. Resolve mislabeled, missing and duplicated sites required by that scenario. Save the reviewed catalog and run a dedicated startup and named-slot check. List the tested terrain version and required mods.
- Maintain an explicit list of validated terrains. A shared asset pack gives other maps a head start on discovery. Their coverage depends on the structures and overrides each map actually uses.

## Local asset inventory

I read the PBO entry tables in the installed Arma 3 dedicated-server data and Workshop CUP Terrains Core 1.19.3. Counts are P3D entries, including props, visual variants and pieces of the same building. They measure the size of the naming inventory and do not measure what is placed on any map. Model paths shown below are inside the corresponding PBO.

| Source | PBOs inspected | P3D entries | Distinct basenames within source |
| --- | ---: | ---: | ---: |
| Base Arma 3 structure archives | 11 | 1,100 | 1,100 |
| Apex structure archives | 8 | 939 | 939 |
| Malden structure archive | 1 | 321 | 321 |
| Contact/Enoch structure archives | 9 | 1,016 | 1,016 |
| CUP Terrains Core | 115 | 5,610 | 5,306 |
| RHS Terracore | 14 | 489 | 489 |
| Arma Realistic Map Assets V2 | 4 | 59 | 59 |

## First-pass rules

| POI | Verified examples | Proposed match and treatment |
| --- | --- | --- |
| Lumber mill | Contact `sawmill_01_f.p3d`. CUP `ind_sawmill.p3d`, `pila.p3d`. | Match the sawmill family. Add an exact CUP rule for `pila/pila.p3d`. Loose timber and sawmill props are supporting evidence. |
| Mineral mine or quarry | Contact `mine_01_warehouse_f.p3d` and `mine_01_conveyor_begin_f.p3d`. CUP `ind_quarry.p3d` and `ind_coltan_main_ep1.p3d`. | Match `mine_01_`, `ind_quarry` or `ind_coltan_` families within their known asset groups. Group conveyors, rails and mine buildings into a site. Keep a quarry's resource configurable. The reviewed Chernarus placement of the CUP quarry model at approximately [12904, 6267] is a Factory candidate. The map-specific correction leaves other instances of the quarry model eligible for their original label. |
| Oil extraction | CUP `ind_oil_pump_ep1.p3d`. RHS Terracore `bis_ind_oil_pump_02.p3d`. | Match the known oil pump and tower families. CUP puts them under `ind_oil_mine`; match by complete model family so the mineral-mine rule does not pick them up. |
| Oil refinery | No refinery-specific anchor confirmed in the review. | Leave authored or match an exact model after reviewing it for that terrain. Tanks, pumps and smokestacks can support an industrial marker without determining a refinery. |
| Fuel depot | CUP `fuel_tank_big.p3d`. Base `reservoirtank_airport_f.p3d` is a review candidate. | Admit known fuel-storage models. Keep Arma reservoir models in review until their use is verified. Malden's `reservoirtank_01_military_f.p3d` is packaged under `infrastructure/watersupply`. The Chernarus player audit showed that the CUP small-tank model is used as a household propane tank. It stays in the unmatched-model report and cannot create, join or extend a fuel depot. Pumps, gas-station signs and canisters provide separate evidence. |
| Equipment factory | Base `factory_main_f.p3d`. Contact `factory_02_f.p3d`. Apex `scf_01_boilerbuilding_f.p3d` under `sugarcanefactory_01`. | Match known factory buildings as industrial candidates. Assign the equipment production role in the scenario after review. The CUP cement-works mill building variants are exact factory anchors. Their generic Factory label leaves production capability for campaign assignment. A boiler building, sign, smokestack or conveyor alone does not establish an equipment works. |
| Weapons depot | CUP `ammostore2.p3d`. | Use the specific asset family to find a candidate. A generic shed or warehouse needs author assignment. |
| Warehouse | Apex `warehouse_01_f.p3d`, `warehouse_02_f.p3d`. | Match standalone warehouse families. A mine warehouse belongs to its mine candidate unless the author defines a separate inventory there. |
| Farm | Contact `greenhouse_01_f.p3d` and `barn_02_f.p3d`. CUP `barn_w_01.p3d`. | Treat these as farm evidence. Review the cluster and nearby fields. An isolated barn need not represent a production site. |
| Airport | Base `airport_tower_f.p3d`. Apex `airport_01_terminal_f.p3d`. CUP `runway_beton.p3d`. | Group runway and airport buildings. Exclude standalone lamps, benches and signs as anchors. Author virtual garage spawn positions separately. |
| Hospital or clinic | Base `hospital_f.p3d`. CUP `a_hospital.p3d`, `nemocnice.p3d`, `cup_opx_clinic.p3d`. | Match verified hospital and clinic buildings. Hospital access roads and benches are supporting objects. |
| Port or freight terminal | Base `nav_pier_m_f.p3d`. Apex `drydock_01_middle_f.p3d`. CUP `nav_pier_m.p3d`. | Review a waterfront cluster. A single pier is evidence for a pier, with freight use set by the scenario. |
| Railway and rail terminal | Contact `rail_station_big_f.p3d`, `rail_track_25_f.p3d`. CUP `rail_station_big.p3d`, `rails_25.p3d`. | Use station buildings to suggest terminals and the tracks to suggest symbolic links. Exclude guardrails, crane rails and target rails. |
| Settlements and military sites | CUP `mil_barracks.p3d` and `mil_guardhouse.p3d`. Local RHSPKL `rhspkl_fortified_nest_big.p3d`. | Start towns and cities from the terrain's named locations. Treat groups of military structures as base candidates. MOB, FOB, COP and PB describe campaign roles. FARPs and off-map gateways also need author assignment. |

## Discovery behavior

1. Match the normalized full P3D path and optional config class. Prefer exact path rules and constrained name families over loose substring searches. `typeOf` can be empty for terrain objects, so use the model path returned by `getModelInfo` as primary evidence. [Terrain object query](https://community.bohemia.net/wiki/nearestTerrainObjects) · [Model information](https://community.bohemia.net/wiki/getModelInfo) · [Class name](https://community.bohemia.net/wiki/typeOf)
2. Keep one candidate marker per site. Record its supporting model paths and placement coordinates. Ruin variants can identify a damaged site. Signs, decals, proxies and isolated parts should not create separate site markers.
3. Report unmatched **placed** building models by model namespace with counts and sample coordinates. A report of installed assets cannot identify missed map placements. Compare the candidate markers against an independent Eden survey and count confirmed sites, false positives, missed sites, and duplicate markers by type.
4. Store map-specific additions, exclusions and corrected labels beside the scenario. Keep confirmed IDs stable across discovery runs and saved games. Rule packs recognize models already present on the terrain and do not add mod requirements to the campaign.

## Running the survey addon

Load the optional terrain survey addon in a dedicated survey profile. It writes review candidates and unmatched models to the RPT. The campaign still loads its reviewed scenario catalog. For a local Eden preview, load the optional addon and run the following from the local debug console.

```sqf
[] spawn {
    private _inventory = call DCAC_Survey_fnc_inventory;
    private _result = [_inventory, worldName, [], call DCAC_Survey_fnc_readRunways, call DCAC_Survey_fnc_readTowns] call DCAC_Survey_fnc_classify;
    [_result select 0] call DCAC_Survey_fnc_showMarkers;
};
```

The first pass queries placed structures and a set of related terrain object categories. Named locations, road links and other object categories need separate collection. Nearby detections are grouped by their game-site role. Oil extraction uses a provisional 350-meter connection between related models, calibrated against Takistan. Provisional links are 250 m for mines, quarries and airfields, 180 m for industrial buildings, 140 m for lumber mills, 125 m for fuel storage, and 120 m for rail stations and warehouses. Other represented types use 80 m. A link joins neighboring structures, so a site can be wider than its link distance. These settings need map-specific author review. A compatible nearby depot or warehouse can be attached to the closest primary site. The candidate preserves its primary type, additional roles, and the evidence for each structure. Authored map overrides can split or merge candidates after review. Unmatched records include the model path, count and a sample position.

## Airports and airfields

Survey the primary and secondary instrument landing approaches authored in `CfgWorlds`. Each configured approach supplies an Airfield candidate even when the scanner sees no terminal. Distinctive airport buildings join the nearest approach when they fall within 650 meters of its threshold or a taxi point. This accommodates large airports with buildings across aprons or parallel runways. Several CUP hangar and control-tower models also corroborate an approach within 350 meters. Distant military structures remain unmatched, and distinctive airport buildings still provide review candidates on maps with incomplete runway configuration.

The approach position and taxi points are survey evidence. Scenario authors define aircraft spawn points and validate available services. Unconfigured runways without recognized buildings still need independent terrain review.

## Settlements on large terrains

Altis is the first large campaign terrain for settlement discovery. The survey reads named villages, towns and capitals from the terrain configuration. Each settlement has one marker, a terrain-backed name and boundary, and a provisional starting population of 120, 450 or 1,200 according to size. The values are gameplay defaults that scenario authors can revise. A settlement has no economic capability unless one is assigned.

An unclaimed minor fuel depot joins the nearest eligible town when every mapped structure of the depot lies within that town's configured ellipse expanded by 125 meters. The town inherits the local fuel capability and retains the depot's position and evidence. Major depots, airfield or oil-field attachments, and Industrial Park facilities retain their existing roles. Exact fuel pump models qualify as local fuel evidence. Decorative gas-station signs and roofs remain unmatched. A verified CUP church model supplies a neutral civic landmark with no inherent capability.

On Ivanivkova, the reviewed Metal Factory label stays outside the town list and the airport label joins the existing Airfield as evidence.

## Military installations

Plopka Base and Military Storage Base appear as Military Installation POIs on Ivanivkova. The survey uses the map's named footprint as a starting estimate. A footprint under 10 hectares is Minor and a footprint of 10 hectares or more is Major. Both initial candidates have map ellipses of about 2.8 hectares and are provisionally Minor. A field review can correct the footprint before campaign authoring. A size tier grants no automatic stock, services or garrison.

An installation absorbs a fuel depot when all of its mapped storage evidence lies within the military footprint or when the observer has approved a specific service point. The resulting POI retains the depot location and fuel tier. On Altis the airport barracks are an identified Minor Military Installation, with the gas station across the road associated with that compound. The runway and passenger facilities retain their separate Airfield POI.

## Fuel scale and industrial parks

Fuel storage defaults to **Minor fuel depot**. Gas stations and small tank groups use this tier. **Major fuel depot** is a reviewed designation for bulk storage serving large industry or oil production. Tank count alone never promotes a depot. The survey can accept reviewed major-depot positions, and requires corroborating nearby industrial or oil-production evidence before it applies the designation. There is currently no reviewed major depot in the bundled survey.

An **Industrial Park** is one POI representing a concentration of facilities. The survey suggests a park when an identified factory has at least three compatible sites, at least two site types, at least six matched structures, and a footprint at least 180 meters across. Candidate sites must be within 325 meters of the factory anchor. One map marker represents the park and its combined capabilities. The candidate keeps its footprint, structure evidence, facility positions and the highest confirmed fuel tier. Use the park's ID for campaign ownership and objectives, with its constituent services configured under that ID.

## First-boot terrain cache

Cache terrain discovery once per terrain installation in the dedicated server profile. Check the cache before initializing a new campaign. On a cache miss, scan the placed objects, apply known model rules and group the candidates. Preserve the normalized model paths, site locations, candidate types and supporting evidence. Commit the cache only after the full scan succeeds. On a cache hit, reuse the discovery result and apply the current reviewed scenario catalog and overrides. Scenario edits can use the existing discovery cache when they do not require new evidence.

The optional survey addon keys its terrain inventory with the world name and size, engine build, schema and loaded mod hashes. A loaded mod hash change can invalidate the cache. A non-base mod with an unavailable hash keeps the survey uncached. Record the discovery schema and rules revision. Rescan when the terrain or a relevant asset revision changes. Reclassify retained evidence when only the rules change and the cache still contains the required fields. Keep the prior cache until scanning returns a nonempty replacement.

Use stable site IDs in the reviewed catalog. Construct fresh ownership, inventories and facility status for each new campaign. Existing named saves retain their site mapping and state. When the terrain revision changes, review any removed or relocated site before migrating existing campaigns. Candidate locations without a reviewed label remain available to the survey tools.

Acceptance for #11: use one dedicated profile to start Alpha on a cold cache and Bravo on a warm cache. Log elapsed scan and load times and verify that Bravo uses identical discovery results without scanning, with independent campaign state. Repeat after a simulated terrain revision change and verify a rebuild. An interrupted-cache recovery test remains a follow-up.

## Coverage outside CUP

- **JBAD Buildings** is a priority for a Middle Eastern terrain profile. Lythium lists it as a requirement, and Southern Wardak also names it. JBAD was unavailable in the inspected installations. The public Lythium index below supplies a first set of exact model paths. [Lythium](https://steamcommunity.com/sharedfiles/filedetails/?id=909547724) · [Southern Wardak release](https://forums.bohemia.net/forums/topic/180213-southern-wardak-province-afghanistan-release-thread/)
- **RHS Terracore** is a separate terrain asset library. Its installed oil pump and track models are useful additions to a CUP-based survey. It also appears as a dependency alongside CUP, JBAD and Arma Realistic Map Assets V2 on a GameRealisticMap terrain. [RHSTERRACORE](https://steamcommunity.com/workshop/filedetails/?id=2288691268) · [Latakia Mountains dependencies](https://steamcommunity.com/workshop/filedetails/?id=3065070589)
- **Arma Realistic Map Assets V2** is useful for generated maps. The release explicitly permits some maps to ship selected PBOs, so an absent Workshop dependency does not exclude its models. The inspected archives include `arm_hut01.p3d` and related Sahel models. [Arma Realistic Map Assets V2](https://steamcommunity.com/workshop/filedetails/?id=2982306133)
- **Apex, Malden and Contact/Enoch** are separate rule groups within official Arma assets. **MBG Buildings**, **PMC_OPX** and **PMC_AGS** are worth tracking for legacy terrains and only need explicit coverage when a target terrain uses them. Rosche 2.0 replaced its MBG buildings with its own models while retaining CUP Core. [Terrain Builder template libraries](https://pmc.editing.wiki/doku.php?id=arma3%3Aterrain%3Aterrain-builder-templatelibs) · [Rosche development notes](https://forums.bohemia.net/profile/790995-haggerty/content/) · [Rosche workshop page](https://steamcommunity.com/workshop/filedetails/?id=1527410521)

## Map-specific assets

Bohemia's 2024 terrain showcase features nine map releases or packs. Three explicitly report custom building or structure assets in release or showcase material: Sa'hatra, Taunus and Global Operations Terrains. The installed RHSPKL package adds a fourth confirmed example with dedicated hut and fortification model files. Four of nine is a lower bound for this curated sample. It does not estimate how many Workshop maps ship bespoke buildings, or what proportion of placed objects on those maps are bespoke. [Bohemia terrain showcase](https://arma3.com/news/expanding-your-arma-3-experience-with-mods-terrains) · [Sa'hatra release](https://steamcommunity.com/workshop/filedetails/?id=3019928771)

An additional local check found 34 P3Ds in RHSPKL, including eight huts and a fortification, and 128 P3Ds in Mehland's signs archive. The inspected Armavir and Virolahti map packages contained no P3Ds. Those counts describe models packaged with each inspected release. A model can be supplied by a dependency or repack and still appear on the terrain. Record model namespace and the actual placed object during discovery to distinguish those cases.


## RHS Terracore detail

Reviewed all 489 model entries in the 14 installed RHS Terracore archives. For selected families, also read the shipped Arma config classes and model paths.

| Family | Verified example | Treatment |
| --- | --- | --- |
| Oil extraction | `Land_bis_ind_oil_pump_02` (Oil Derrick) and `Land_bis_ind_oil_tower_02` (Oil Tower), in `rhs_structures_a2_port` | Exact model/class aliases to the existing oil-extraction category. Group nearby pumps and towers for review. Ruin variants identify the same family with different condition. |
| Hospital | `Land_rhs_hospital_FW`, `Land_rhs_hospital_LW`, `Land_rhs_hospital_RW` in `rhs_structures_public_2` | Treat nearby wings as one hospital candidate. Retain the three distinct models as evidence. |
| Rail | 23 models in `rhs_structures_a2_port/infrastructure/rail`, including `bis_rails_25.p3d`, `bis_railsn_40.p3d` and `bis_rail_najazdovarampa.p3d` | Track sections can suggest a symbolic route. Crossings, ramps, platform ends and line-end pieces describe the route or support terminal review. |
| Agriculture | Seven models under `rhs_terracore_plants/rice`, including `rhs_rice_01.p3d` and `rhs_rice_n_full.p3d` | Use a field cluster as farm evidence. Individual rice models produce no site marker. |
| Military sites | `Land_bis_barrack_01`, `Land_bis_fortified_nest_big_01` and `Land_rhs_garage_military_01` | Treat a cluster as a military site candidate. Assign the base tier and inventory in scenario data. |
| Civilian fabric | `rhs_hut_01.p3d`, `rhs_village_house_01_t1.p3d`, `rhs_hruschevka_5f_l_01.p3d` | Use with named settlement boundaries or building density. Do not create a town marker for each house. |

The audit did not identify stand-alone models that establish a fuel depot, refinery, equipment factory, lumber mill, or airfield for this pack. It primarily adds aliases and supporting evidence to the broader rules.

## Name sources without asset downloads

| Source | What we can use |
| --- | --- |
| JBAD developer GitHub | The linked repository returned “This repository is empty” when checked via the GitHub API. It supplies no package inventory. [JBAD repository](https://github.com/M1lkm8n/jbad) |
| ALiVE public Lythium index | The SQF file has 264 distinct P3D paths, 105 beginning with the JBAD namespace. Verified examples include `jbad_ind_coltan_main.p3d`, its ruins variant, `jbad_hangar_2.p3d`, and the `jbad_ind_fuelstation_build.p3d` and `jbad_ind_fuelstation_shed.p3d` service-station buildings. This samples models used by Lythium and is not a full JBAD inventory. [Lythium index](https://github.com/ALiVEOS/ALiVE.OS/blob/master/addons/main/static/lythium_staticData.sqf) |
| Other ALiVE indexes | The Virolahti and RHSPKL static-data files are readable from GitHub. They are useful terrain-specific model references. The marker audit still needs its own current placed-object comparison. [Virolahti](https://github.com/ALiVEOS/ALiVE.OS/blob/master/addons/main/static/vt7_staticData.sqf) · [RHSPKL](https://github.com/ALiVEOS/ALiVE.OS/blob/master/addons/main/static/rhspkl_staticData.sqf) |
| GameRealisticMap | The plain-text Sahel and Central Europe profiles contain exact P3D paths and grouped model choices. Sahel confirms paths for the `arm_hut01` family. Central Europe includes Arma sawmill and fuel-station models. These are generator presets and do not list every asset in an installed pack or every placement on a generated map. [Sahel preset](https://github.com/jetelain/ArmaRealMap/blob/master/GameRealisticMap.Arma3/Builtin/Sahel.grma3a) · [Central Europe preset](https://github.com/jetelain/ArmaRealMap/blob/master/GameRealisticMap.Arma3/Builtin/CentralEurope.grma3a) |
| PMC Opteryx and AGS | PMC documents Terrain Builder template sets and separate asset downloads. A template or asset manual is enough to start when available. Verify the template version against a target map before adding legacy rules. [Template libraries](https://pmc.editing.wiki/doku.php?id=arma3%3Aterrain%3Aterrain-builder-templatelibs) · [PMC asset downloads](https://www.pmctactical.org/arma3/downloads.php) |

## JBAD detail

The installed JBAD archives contain 1,020 model files. The dedicated Lythium survey placed 115 of those model paths in the scanned terrain object categories. The classifier distinguishes direct site evidence from structures that need an existing site nearby.

| Family | Survey treatment |
| --- | --- |
| Fuel station | A working pump model creates a minor fuel candidate. Its building or shed can attach within 35 m. The sign stays unmatched. |
| Airfield | Hangars and the military control tower attach near a configured approach or taxi point. A distant hangar or tower remains unmatched. |
| Coltan mine | The main mine model establishes the site. Exact conveyor, hopper and companion building models can support a mine within 150 m of its main building. |
| Oil and lumber | The working oil-pump and sawmill models can establish their own site types. A sawmill pen attaches within 100 m of a sawmill. |
| Civilian | Exact mosque and general-store models attach as evidence within a named settlement footprint. They add no economic capability or separate marker. |

Generic sheds, garages, residences, walls, unassociated military buildings and signs remain available in the unmatched report for independent terrain review.
