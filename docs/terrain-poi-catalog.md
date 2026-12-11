# Campaign points of interest

Catalog and first adapter layout for [issue #11](https://github.com/Bigg-ie/annihilation-dcac/issues/11). The examples describe fictional game mechanics. The initial layouts use authored game positions.

| Category | Location | Campaign purpose | Terrain data |
| --- | --- | --- | --- |
| Resources | Mineral mine | Supplies industrial raw materials. | Mapped extraction site and material type |
| Resources | Lumber mill | Supplies construction and reconstruction materials. | Mapped sawmill or timber-processing site and material output |
| Resources | Farm | Supplies food for civilian relief or sustainment when those mechanics use it. | Farm footprint and product type |
| Industry | Oil refinery | Converts crude or a scenario-specified feedstock into usable fuel. | Mapped refinery site and configured feedstock |
| Industry | Industrial Park | One map POI and campaign site that provides the combined services of its facilities. | Reviewed boundary, capability tags and facility service points |
| Industry | Factory | Produces or repairs equipment according to its configured capabilities. | Mapped industrial site and production capability tags |
| Storage | Fuel depot | Minor depots provide local fuel access. Major depots represent reviewed bulk industrial storage. | Fuel-storage evidence and reviewed scale |
| Storage | Weapons depot | Stores and issues weapons and ammunition. | Mapped storage facility and storage capabilities |
| Storage | General warehouse | Holds construction material, industrial inputs and relief cargo. | Mapped storage facility and storage capabilities |
| Bases | Military Installation | Existing military compound with a Minor or Major footprint tier. Scenario-defined services and objectives can use its site ID. | Reviewed footprint and configured services |
| Bases | Main operating base (MOB) | Player-selected main staging point for respawn, reinforcements and equipment. | Eligible starting regions, standard MOB footprint and template-relative spawn and service points |
| Bases | Forward operating base (FOB) | Forward staging and resupply with fewer services than a MOB. | Authored spawn, parking and service points |
| Bases | Combat outpost (COP) | Small persistent position for a local garrison and nearby missions. Can be built on suitable open ground. | Placement footprint and slope limits, garrison slots and access |
| Bases | Patrol base (PB) | Temporary patrol position with limited capacity. Can be built on suitable open ground. | Placement footprint and slope limits, access |
| Aviation | Forward arming and refueling point (FARP) | Small forward aircraft service point with finite stock. | Landing and service points, supported aircraft categories |
| Aviation | Airport or airfield | Supports aircraft basing and cargo. Expose available services per airfield. | Airfield boundary and virtual garage aircraft spawn positions |
| Civilian | Village, town or city | One neutral settlement POI with a starting population. A nearby minor fuel depot can supply local fuel through the town's site ID. | District boundary, size tier, population seed and linked service points |
| Civilian | Civic landmark | Recognizable civilian location for map context. | Verified model and position |
| Civilian | Hospital or clinic | Optional civilian care, aid and recovery location. May be part of a settlement. | Treatment capability, service point and associated settlement |
| Logistics | Port or ferry terminal | Optional cargo transfer between land and sea, or entry point for imports. | Waterfront transfer point, road access and supported connections |
| Logistics | Rail terminal | Transfers cargo between road and abstract rail on maps with a rail network. | Transfer point and connected rail segments |
| Logistics | Off-map entry point | Brings external inputs such as crude into a campaign using a scenario-defined gateway. | Connection to an airfield, port or approved road entry |
| Logistics | Bridge or other route crossing | Route feature whose availability can affect travel and freight. | Link ID, path geometry and associated crossing |
| Logistics | Railway | Abstract freight route with capacity and travel time. Stations and terminals are the locations on that route. | Endpoints, corridor geometry and route mode |

## Identifying sites on a terrain

[Verified vanilla and CUP model names, candidate rules and custom map coverage](poi-discovery-research.md).

The adapter currently loads authored site records. It does not scan the terrain during mission startup. The production authoring workflow can use a separate discovery pass to help review new maps:

- Start with named locations and verified terrain object or model identifiers. Group nearby objects into one site candidate. Use distinctive evidence for the type, such as sawmill assets for a lumber mill or a qualifying tank structure for a fuel depot. Generic industrial buildings and terrain shape alone can flag a site for review.
- Report each candidate's coordinates, supporting evidence and possible types. Leave ambiguous candidates unclassified, and let the scenario author confirm, relabel or dismiss them. A map's reviewed site record wins over any later discovery result.
- Compare the candidate report with an independent editor or map survey for each terrain. Track confirmed sites the scan missed, false candidates and duplicate detections. A missed site can be added directly to the authored catalog. Keep the reviewed site IDs stable for named saves.

The planned discovery pass runs on the first boot of each terrain revision and caches the result in the dedicated server profile. Fresh campaigns reuse that layout and initialize their own state. See [first-boot terrain cache](poi-discovery-research.md#first-boot-terrain-cache).

## Civilian population and reputation

Initialize a town's remaining population from its reviewed population seed when creating a new campaign slot. Store the remaining population and processed casualty events in the slot. The simulation can spawn a bounded sample of civilians near players. Spawning and despawning adjust the active sample, while confirmed casualties reduce the resident population once per civilian. Counts stop at zero and persist across reloads.

Record a town's first transition to zero population as a campaign event. Other towns receive the news and reduce their reputation toward the responsible faction when that faction is known. Save the event and its reputation effects together so a restart or repeat notification cannot apply the penalty twice. Exact spawn budgets, casualty attribution, propagation and reputation weights belong to the civilian mechanics implementation.

## Terrain adapter

- Use stable scenario-scoped IDs for sites, objectives, connectors and spawn points. Define a display name, type, position or boundary and capability tags. Add named points only where a game mechanic needs them, such as virtual garage aircraft spawns. Abstract freight uses site IDs. A settlement and its hospital can share a footprint while retaining separate IDs.
- Give a site multiple capabilities where appropriate. A MOB can contain a fuel depot and an airfield. Use separate records when independent ownership, inventory or repair matters. Put starting control and inventories in scenario configuration and current values in the named save.
- Use one POI per functional site where reviewed boundaries and purpose support grouping. Individual facilities provide capability tags and precise service points. An industrial park can unite industrial facilities, a town or city can include its civilian services and local fuel, and an installation can incorporate a depot that serves the compound.
- Define route endpoints, mode and authored paths separately from sites. Record any bridges or terminals a route depends on. #17 owns freight capacity, stock and lead times. #20 owns capture and victory effects. #31 owns damage and repair. The adapter supplies layout and starting conditions for those systems.
- Keep objectives separate from POI types. A scenario may designate a site, district or crossing as an objective through its existing ID.

The [player-placed MOB design](mob-placement.md) defines a separate campaign setup step using the starting control regions and a standard layout.

## Terrain placement for COPs and PBs

- Treat open terrain as a candidate on any supported map. The scenario can seed starting positions, and the same terrain checks apply to sites placed during play.
- Check the whole footprint at the proposed position and orientation. Check the steepest sampled grade and the total height change across the footprint to catch a flat center with steep edges. Require a contiguous clear area large enough for the layout and its entrances. Check for water and overlap with buildings, blocked terrain objects or existing sites.
- Use relative elevation to rank otherwise valid sites when the placement objective favors higher ground. A level high point can qualify, and so can a lower site that fits the scenario. Set footprint and slope limits per layout after testing them in Arma.
- Use the same checks for player placement and campaign-selected sites. When a placement is accepted, save its site ID, layout, position, orientation, ownership and construction stage in the active campaign slot.
- Verify on Altis and the second terrain that sufficiently large gentle ground is accepted, a footprint spanning a steep edge is rejected, and a cramped site is rejected. Reload a named slot and confirm the constructed site returns at the same position and orientation.

### Field construction handoff

Player-built encampments, sandbag barriers, shelters and static emplacements belong to a separate field construction system. The system can use the terrain adapter's footprint, slope, clearance and elevation checks. COPs and PBs remain campaign sites with their own identity and services.

Record individual placements and any temporary camp grouping in field construction state. Keep POI registration, map-wide objectives and base services explicit. Field construction owns build costs, dismantling, cleanup and any persistence for temporary pieces.

## First playable terrain pair

On Altis, start with two faction staging bases, storage for both sides, contested settlements, an airfield or FARP, and a small supply chain with one source, one processor and at least two road links. Use shared routes and inventory types to give sites a reason to matter. If the first scenario has a refinery, crude can enter through a scenario-defined import gateway before a local extraction site is added.

Recommend Stratis as the second terrain for adapter verification. Reuse the same location schema with a smaller site graph, distinct spawn points and at least one viable supply connection. Rail and industrial facilities should appear where the scenario supports their role. Verify that Alpha and Bravo on one terrain can share the scenario layout while retaining separate site state, and that the other terrain loads its own locations and routes.

Consider power substations, water treatment, communications sites and local oil extraction when the corresponding systems can consume their effects. Keep these in reserve until their mechanics need locations.

## In the bundled scenarios

On Altis select **Expanded POI layout** under **Campaign sites** when opening a fresh slot. An existing slot resumes its saved layout. Use **Annihilation - Stratis campaign prototype** to test the second terrain. Alpha and Bravo are scoped to the selected terrain.

The expanded Altis layout includes the reviewed Kavala, Aggelochori, Zaros, Lakka and Pyrgos settlements. They join the original Gravia site, which retains its existing ID and scenario position. Zaros, Lakka and Pyrgos carry a minor fuel service. Two reviewed stations and the Altis Airport Barracks are also campaign sites. The barracks owns its fuel service point across the road. These are authored records and can load without the optional survey addon.

Fresh expanded slots persist the starting civilian population and service locations in their campaign state. Population updates and reputation effects are handled by the later civilian mechanics. The added road links describe abstract connections between the authored sites.

The initial road and transfer links are abstract edges between site IDs. In this build they are visible to campaign code and persist with the scenario. Production, routing vehicles along terrain paths, capture rules and fortification placement are separate work.

## Automatic terrain climate

New campaigns default to Automatic in the Terrain climate mission setting. A 24-by-24 grid samples land cells using ground materials, surface clutter, and nearby tree models. The server counts evidence for arid, temperate, tropical, and arctic. Sea, beach, and paved samples do not vote. A class needs enough classified land cells, a majority of those votes, and a lead over the runner-up. The RPT records the leading surface types, vote totals, and whether the result came from a scan or cache.

The server stores the survey by terrain, engine build, and loaded mod hashes in its profile. Restarting or starting another campaign on an unchanged terrain reuses the result. A mission override selects a climate for a fresh campaign and leaves the survey cache intact. Campaign checkpoints retain their selected climate.

Ambiguous maps report as undetermined. The Altis prototype keeps its existing arid vehicle finish in that case. Temperate, tropical, and arctic selections currently use the woodland JTF vehicles until dedicated jungle and winter finishes are available.
