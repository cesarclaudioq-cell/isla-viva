# ISLA VIVA — Roblox prototype source 0.5.0-dev

Independent Roblox/Luau project for **ISLA VIVA – El desafío de los millonarios**. This source is not yet a published experience or a tested place file.

## Implemented in this development branch

- Server-owned player survival state and periodic HUD synchronization.
- Basic expedition registration; Studio permits solo testing, while published sessions require the configured minimum of 8 players and cap at 12.
- Procedural first-pass Jurassic island: terrain, river, bridge, temporal station, rival camp, ancient ruins, chest, water spring, extraction gate, vegetation and atmospheric lighting.
- Cross-device ProximityPrompt interactions for joining, collecting water, finding the key, opening the treasure chest and extracting the relic.
- Server-side inventory validation; the ancient key is consumed to open the chest and the relic must be carried to the extraction gate.
- Expedition objective text displayed in the HUD.
- Temporary alliances now support invitations, accept/decline, expiry, leader handoff and disconnect cleanup.
- The mobile HUD includes create-alliance, invite-nearby, accept/decline invitation and break-alliance controls.
- Invitations expire after 30 seconds and the server checks same-expedition membership, leadership, capacity and physical proximity.
- Expedition rounds track each participant's outcome and finish when all participants extract, are eliminated, disconnect or the 30-minute timer expires.
- Energy drains while moving and recovers while resting.
- The temperature HUD field is currently a placeholder value; biome/weather temperature simulation is not implemented yet.
- Server-side dinosaur AI module supports patrol, target acquisition, pathfinding pursuit and cooldown-based non-graphic attacks for rigged NPC models tagged IslaVivaDinosaur.
- Dinosaur attacks and survival needs use the same authoritative player-health value.
- Downed players can be revived by another living participant in the same expedition using a hold-to-help ProximityPrompt; the rescue window is 45 seconds.
- If not revived, the player is eliminated and a percentage of droppable expedition inventory appears as physical loot that other participants in the same match can collect.
- Existing survival and inventory foundations retained in the project.

## First vertical slice flow

1. Spawn at the **Temporal Station**.
2. Use the expedition console to enter the Jurassic round.
3. Explore the jungle and cross the river bridge.
4. Examine the ancient stele in the ruins to obtain the key.
5. Open the millionaire's chest and recover the relic.
6. Reach the extraction portal with the relic to finish the expedition.

A spring provides water during the journey. The camp, ruins and extraction gate are arranged as recognizable landmarks.

## Visual standard

The conceptual trailer remains the visual target. The current map is a **procedural blockout**, not the final cinematic art pass. It establishes scale, layout, atmosphere and gameplay landmarks. It still needs custom hero assets, detailed dinosaur models and animation, authored vegetation/rocks, sound, effects, polished architecture and real-device optimization. Do not present this blockout as the finished visual quality.

## Open in Roblox Studio

Roblox Studio runs on Windows and Mac, not Android: https://create.roblox.com/docs/studio/setup

The project uses Rojo and the roblox/default.project.json mapping. On Windows, the source should be synced into Studio with Rojo, then tested in a separate unpublished place. Follow the exact setup steps in the technical status document.

## Verification status

- Source version: **0.5.0-dev**, branch: roblox-foundation-stabilization.
- The source files have been saved and re-fetched from GitHub to verify that the branch contains them.
- It has **not** been run in Roblox Studio, tested with multiple clients, tested on Android, or published.
- Terrain generation, ProximityPrompt interaction, character teleporting and all Lua runtime behavior still require Studio verification.
- The generated island does not yet contain a fully animated dinosaur AI or final imported art assets.

## Still required before public release

- Roblox Studio run and error-log review; test with 1 Studio client and then 8–12 clients.
- DataStore persistence, retry/failure handling and profile migration.
- Full cross-server matchmaking and session reservation; the current player list is server-local.
- Studio verification of revive timing, physical loot pickup, and character movement restoration.
- Biome/weather temperature simulation and related gameplay effects.
- Alliance invite/accept/leave/betrayal flow and secure player-to-player trading.
- Dinosaur models, rigging, animation, audio and scene integration; the AI module is prepared but needs tagged creature models and Studio verification.
- Hero environment assets, scene polish, audio, VFX and mobile performance profiles.
- Marketplace receipt processing, permanent entitlement restoration and policy review.
- Spectator mode with free predictions only; no betting or paid chance-based rewards.

No paid random crates or betting. Permanent entitlements are separate from match-carried items and are never removed by elimination.