# Campaign points of interest

Catalog and first adapter layout for [issue #11](https://github.com/Bigg-ie/annihilation-dcac/issues/11). The examples describe fictional game mechanics. The initial layouts use authored game positions.

| Category | Location | Campaign purpose | Terrain data |
| --- | --- | --- | --- |
| Resources | Mineral mine | Supplies industrial raw materials. | Resource type, loading point, freight access |
| Resources | Lumber mill | Supplies construction and reconstruction materials. | Material output, loading point, freight access |
| Resources | Farm | Supplies food for civilian relief or sustainment when those mechanics use it. | Product type, collection point, service area if needed |
| Industry | Oil refinery | Converts crude or a scenario-specified feedstock into usable fuel. | Industrial site, loading point, freight access |
| Industry | Factory | Produces or repairs equipment according to its configured capabilities. | Production capability tags, loading and equipment exit points |
| Storage | Fuel depot | Stores and distributes fuel. | Storage capability, loading point |
| Storage | Weapons depot | Stores and issues weapons and ammunition. | Storage capabilities, loading point |
| Storage | General warehouse | Holds construction material, industrial inputs and relief cargo. | Storage capabilities, loading point |
| Bases | Main operating base (MOB) | Main staging point for respawn, reinforcements and equipment. | Staging area and authored spawn, parking and service points |
| Bases | Forward operating base (FOB) | Forward staging and resupply with fewer services than a MOB. | Authored spawn, parking and service points |
| Bases | Combat outpost (COP) | Small persistent position for a local garrison and nearby missions. Can be built on suitable open ground. | Placement footprint and slope limits, garrison slots and access |
| Bases | Patrol base (PB) | Temporary patrol position with limited capacity. Can be built on suitable open ground. | Placement footprint and slope limits, access |
| Aviation | Forward arming and refueling point (FARP) | Small forward aircraft service point with finite stock. | Landing and service points, supported aircraft categories |
| Aviation | Airport or airfield | Supports aircraft basing and cargo. Expose available services per airfield. | Runway or landing area, parking, cargo and service points |
| Civilian | Town, large town or city | Settlement with local civilian standing, aid demand and reconstruction. Use one type with a size tier. | District boundary, size tier, connected services |
| Civilian | Hospital or clinic | Optional civilian care, aid and recovery location. May be part of a settlement. | Treatment capability, service point and associated settlement |
| Logistics | Port or ferry terminal | Optional cargo transfer between land and sea, or entry point for imports. | Waterfront transfer point, road access and supported connections |
| Logistics | Rail terminal | Transfers cargo between road and abstract rail on maps with a rail network. | Transfer point and connected rail segments |
| Logistics | Off-map entry point | Brings external inputs such as crude into a campaign using a scenario-defined gateway. | Connection to an airfield, port or approved road entry |
| Logistics | Bridge or other route crossing | Route feature whose availability can affect travel and freight. | Link ID, path geometry and associated crossing |
| Logistics | Railway | Abstract freight route with capacity and travel time. Stations and terminals are the locations on that route. | Endpoints, corridor geometry and route mode |

## Terrain adapter

- Use stable scenario-scoped IDs for sites, objectives, connectors and spawn points. Define a display name, type, position or boundary, capability tags and named points such as parking, loading or landing. A settlement and its hospital can share a footprint while retaining separate IDs.
- Give a site multiple capabilities where appropriate. A MOB can contain a fuel depot and an airfield. Use separate records when independent ownership, inventory or repair matters. Put starting control and inventories in scenario configuration and current values in the named save.
- Define route endpoints, mode and authored paths separately from sites. Record any bridges or terminals a route depends on. #17 owns freight capacity, stock and lead times. #20 owns capture and victory effects. #31 owns damage and repair. The adapter supplies layout and starting conditions for those systems.
- Keep objectives separate from POI types. A scenario may designate a site, district or crossing as an objective through its existing ID.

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

The initial road and transfer links are abstract edges between site IDs. In this build they are visible to campaign code and persist with the scenario. Production, routing vehicles along terrain paths, capture rules and fortification placement are separate work.
