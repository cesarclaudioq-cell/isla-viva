# ISLA VIVA — Roblox prototype source 0.1.0-dev

This is a separate Roblox/Luau source project. It is not yet a published Roblox experience or a tested .rbxl place.

## First vertical-slice systems
- Server-owned survival state: health, hydration, food and energy.
- Accelerated in-world time; survival needs pause while disconnected.
- Inventory catalog separates droppable expedition items from permanent entitlements.
- On-elimination drop logic for match-carried items; permanent purchases remain owned.
- Temporary alliances for up to four participants and a leave/betrayal action.
- Prototype expedition state, sample missions and temporary mobile HUD.
- Remote request rate limiting; inventory and survival remain server-authoritative.

## Next playable slice
A single Jurassic expedition: temporal-station lobby, one jungle region, safe spawn, rival camp, key clue, loot chest and return/treasure gate.

## Open in Roblox Studio
Roblox Studio is available on Windows and Mac, not Android. Official setup: https://create.roblox.com/docs/studio/setup

The project uses Rojo. On a supported computer, install Rojo, run `rojo serve default.project.json`, then connect the Rojo Studio plugin. Scripts can also be copied manually into the services mapped by the project file.

## Important
- Test in a separate unpublished experience first.
- Not yet tested in Roblox Studio.
- Marketplace receipt processing, persistent DataStore integration, combat validation, loot spawning, full matchmaking and anti-exploit checks remain to be implemented.
- Permanent purchase entitlements are never removed by elimination. Expedition copies/consumables can be dropped according to match rules.
- No paid random crates or betting. Spectator predictions are free polls only.
- High visual fidelity is a target, not yet achieved by this code scaffold. Use custom environment assets, streaming and LOD; test on real mobile devices.
