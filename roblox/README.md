# ISLA VIVA — Roblox prototype source 0.2.0-dev

This is a separate Roblox/Luau source project. It is not yet a published Roblox experience or a tested .rbxl place.

## Current prototype systems
- Server-owned survival state: health, hydration, food and energy.
- Accelerated in-world time; survival needs pause while disconnected.
- Inventory catalog separates droppable expedition items from permanent entitlements.
- On-elimination drop logic for match-carried items; permanent purchases remain owned.
- Temporary alliances for up to four participants and a leave/betrayal action.
- Prototype expedition state, sample missions and a mobile HUD.
- Remote request rate limiting; inventory and survival remain server-authoritative.
- Initial player state is sent automatically and the survival HUD refreshes from server state.
- Match reset now preserves the active expedition identifier.
- Critical hunger/dehydration damage can correctly reduce health to zero and enter the Downed state.

## First playable slice
A single Jurassic expedition:
1. Temporal-station lobby and expedition sign-up.
2. One carefully composed jungle region with a safe spawn.
3. Rival camp, a discoverable key clue and a loot chest.
4. A clear treasure/return gate and a short extraction challenge.
5. Mobile-first HUD and touch controls.

The Jurassic expedition is the first target. Other eras will be added as separate content drops, not as unfinished empty maps.

## Visual direction
The conceptual trailer is the visual target, not evidence of existing gameplay. The intended look is a cinematic, richly layered 3D world with custom environment assets, believable water and vegetation, atmospheric lighting, readable characters and polished UI. Use streaming, LOD and adjustable quality so lower-end phones remain playable. Do not replace this art direction with a world made entirely from plain placeholder parts.

## Open in Roblox Studio
Roblox Studio is available on Windows and Mac, not Android. Official setup: https://create.roblox.com/docs/studio/setup

The project uses Rojo. On a supported computer, install Rojo, run `rojo serve default.project.json`, then connect the Rojo Studio plugin. Scripts can also be copied manually into the services mapped by the project file.

## Verification status
- The 0.2.0-dev foundation changes are saved on branch `roblox-foundation-stabilization`.
- Source files were fetched again from that branch after writing to verify the saved contents.
- These scripts have **not** yet been run in Roblox Studio or tested in a live Roblox client.
- Do not treat this branch as a finished or publishable game build.

## Still required before a public playable release
- Open and test the project in Roblox Studio.
- Persistent player profiles and DataStore failure/retry handling.
- Real matchmaking and round lifecycle for 8–12 participants.
- Server-authoritative interactions, loot spawning, elimination/revive and secure item pickup.
- Alliance invitations/acceptance and player-to-player trading with anti-scam confirmation.
- Jurassic environment models, dinosaur AI, animation, sounds, effects and cinematic lighting.
- Touch controls, low/medium/high graphics profiles and real-device performance tests.
- Marketplace receipt processing and permanent entitlement restoration.
- Spectator experience with free predictions only; no betting or paid chance-based rewards.

No paid random crates or betting. Permanent purchase entitlements are never removed by elimination. Expedition copies and consumables may be dropped according to clear match rules.