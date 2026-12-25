# Our Little World

## V0.3 · Build Our Home

**[Private release 19](https://www.roblox.com/games/79412586069118)** on 25 December 2026. Studio saved version 18 at 16:32 and confirmed publication at 16:33. Version History showed 19 at that minute. Its status column was clipped. Open Cloud confirmed PRIVATE and the original root place after publication. The connected place passed a solo movement, cottage entry, gathering and floor construction smoke test. The final Edit check matched all 11 runtime sources and found no test helpers. Computer Use was confined to the publication workflow. Handoff at approximately 16:37 Bangkok time, about 40 minutes elapsed.

Local recovery files and SHA-256 digests

- [Final clean V0.3](Our%20Little%20World%20V0.3.rbxl) · `3AA6C644A6C0744CD8613E21F286DF845D1D2796DD65A60069A1218B32891C07`
- [Earlier playable checkpoint](Our%20Little%20World%20V0.3%20checkpoint.rbxl) before seat and follower fixes · `C3F5FBCA4A4E043BBCBE99D1783FAEBC44DE7548F2E3070BDA27C8E20287FCC4`

Started 25 December 2026 at 15:56 Bangkok time. Feature work stopped well before 17:36. One Studio writer used a disposable local copy of V0.2, with specialists supplying local construction, equipment and animal modules. No new dependencies, third-party assets, credentials, Studio production data access, spending or invitations. Earlier binaries, V0.1 version 7, V0.2 version 16 and prior checkpoints are recovery points.

### Gameplay and evidence

- [Integrated results](qa/v03/result.json) and [reproduction](qa/v03/README.md). Two simulated clients used movement, VirtualInput hotbar and menu clicks, camera targeting and ordinary action keys. The server coordinated timing, tested respawn and observed state. It issued no items. The builder's two wood became 26 after an axe harvest. Two stone became 16 after mining. A floor cost four wood and one stone. The grower cut flowers, planted, watered, harvested three pumpkins and deposited two. The builder took one. Two shared wood plus the grower's two made the door. The builder spent another 13 wood and two stone on three walls and a rotated roof. Both saw the same clearing, house and entry.
- The builder caught a fish by responding to a bite, watered wheat on open ground and recovered and reused a lantern. The grower fed Clover a pumpkin and tested follow and stay. Both opened and folded the personal letter. [Solo checks](qa/v03/solo.json) cover rejected requests, a planted pine grown and chopped for 24 wood and two seeds, and building and using a shared chest and gate beside a fence. The 14 negative and control requests check inventory and object invariants. They are separate from gameplay acceptance.
- [Gameplay video](qa/v03/Build-Our-Home.mp4) is a 62-second cut of four native solo recordings in the same session, with travel omitted. Inspected sampled frames and screenshots. It shows targeted gathering, crafting, previews, entry, a rose minnow catch and spending that fish to set a supper table. The avatar sat and got up with Space. The recording is separate from the simulated multiplayer run. Audio is present at low level. No listening or device acceptance claimed.
- [Viewport evidence](qa/v03/views/) includes the restored co-built home, player-height locations, menu, garden, animal, gate, letter and supper. The center approach now shows both signs more clearly. Red roofs and teal joinery fit the original cottage. Some woodland views are still crowded and nearby animals can overlap players. No visual or fun approval inferred from automation.
- Early runs exposed an inaccurate mouse ray, chat intercepting menu input, competing pet and door prompts, a missed flower, a roof obscuring watering, Clover caught near new walls and nonfunctional stool touch. Corrected input mapping, tool filters, prompt bindings, test aiming, animal clearance and seat touch. A review caught live inventory references in autosave. Snapshots now freeze inventories and chest contents before any yielding writes. Renamed the QA checkpoint attribute to avoid the Gate item ID.

### Persistence and scope

An additional rerun caught Clover starting inside a newly built room while the caller stood outside. Added a bounded search around solid obstacles for followers missing the first part of their trail. The [isolated reproduction](qa/v03/follower.json) restored the cabin, opened its door, initialized Clover at the exact failing location in the test server, then used Q, movement and Q again. She reached the player and stayed. That fixture is excluded from the ordinary multiplayer scenario.

The server uses DataStore OLW_Homestead_03 and key OurHome for the pair. Version 1 stores up to 160 builds, 80 plantings, four animal records, shared supplies and up to 64 per-user inventories. Writes check a server lease and revision. Studio always takes the offline path. The [isolated restore](qa/v03/restored.json) used JSON from the multiplayer run, simulated a competing server and stale writer, restored the actual construction and compared it with the saved inventory, crop, animal and chest records. The cabin reopened in a new Studio session. Live DataStore durability, real two-account joins, controller and touch play remain unverified. Join the same server. A second or offline server can run unsaved. Crashes can lose changes since the last successful write. Wild depletion timers, door state and active leads are temporary.

This is a playable sandbox in the practical sense that both players can acquire, trade and spend resources to create, enter and change their own home. The kit is single-level with forgiving costs, instant recipes, finite placement bounds and no structural simulation. Tables are crafted meals for two. There is no separate cooking minigame, creative bypass, quest, economy, hunger or neglect mechanic. Animal paths can snag on complicated layouts. There is no individual lock on shared construction or storage. The owner and his wife decide whether the pace and controls are enjoyable.

## Script-first verification · 25 December 2026

**PASS on a local V0.2 copy** in roughly seven minutes including setup and visual review. No desktop control, publishing, cloud saves, permission changes, installs or V0.3 edits. The first Studio Play launch disconnected and returned to the start page. All subsequent testing used a disposable copy matching the V0.2 checksum below. Reopened the original place in Edit and checked its four script sources against V0.2, absence of test helpers and PRIVATE visibility. The previous version history check remains the publication evidence.

### Reproduce with Studio MCP

1. Discover tools, list_roblox_studios and identify an available Studio. Use a fresh local copy. Never install the runner in the connected game or in a recovery file. From the repository in PowerShell run

   ```powershell
   $copy = Join-Path $env:TEMP ("OLW-QA-" + [guid]::NewGuid() + ".rbxl")
   Copy-Item -LiteralPath "Our Little World V0.2.rbxl" -Destination $copy
   Get-FileHash -LiteralPath $copy
   Get-Content -Raw -Encoding UTF8 qa/run.luau
   ```

2. Use open_place with file_path set to the copy. Verify the filename, persistedToCloud=false and Edit mode. Pass the full [runner](qa/run.luau) as execute_luau code in Edit. It refuses nonzero place or universe IDs. StudioTestService launches two clients and a server. Studio may open simulation windows automatically and consume noticeable resources. No desktop input is required.
3. Poll Edit with `return workspace:GetAttribute("OLWResult")` until RUNNING becomes JSON. Allow several minutes for launch and the 210-second server watchdog. Treat missing results, timeouts or incomplete client reports as failures. The runner removes its temporary scripts on return. Clear the receipt with `workspace:SetAttribute("OLWResult",nil)`. Verify OLWTest and CheckGate are absent. Discard the copy after use. If a close prompt would interrupt the owner, save only the verified clean temporary file via MCP first.
4. For independent review use [the actual JSON](qa/result.json), [captures](qa/views/), [fishing clip](qa/fishing.mp4), and script_read on ServerScriptService.Gardener and Countryside and StarterPlayer.StarterPlayerScripts.Letter and ClearView in a local copy. No desktop access needed.

### Verified scope and limitations

- TestService registered and passed the two-player spawn and death/respawn test on the simulated server. It was disabled in Edit. StudioTestService returned both client reports through EndTest. A five-second probe had zero connected players, so the runner waits for healthy avatars.
- Both clients used VirtualInput B to open and close Garden, Humanoid movement and visible native prompt holds. Both saw each other's crops, cross-watered, reached maturity, harvested, gained food and saw removal. Both saw bench, flowerpot and lantern placement and removal. Player1 petted and fed Clover. Player2 caught a silver trout. Both opened the card and returned to normal camera control. Placement and removal call the normal GardenAction remote directly. Pointer targeting, actual touch and hosted account joins remain unverified.
- Open Cloud Luau execution-session read was allowed and write was disabled for this experience. Skipped task creation. No credential or scope requests.
- For landscape review use screen_capture in Edit with each [camera position and look target](qa/views.json) at roughly five studs above the surface. Inspected cottage, woodland, meadow, farmland, lake and Sunset Hill. The central cottage view obscures parts of the signs behind lantern posts. Pines crowd the woodland trail. The meadow path, windmill, pier and hill envelope are distinguishable.
- In a separate solo start_stop_play session, follow the runner's waypoints and use Client screen_capture after B, pumpkin placement and maturity, petting, feeding and ReadLetter. The menu and letter were legible. The avatar partly hid Clover during petting. The feed view shows her clearly. MCP logged camera resets to Custom after execute_luau, so the letter image verifies card layout only. The multiplayer test separately checked Scriptable and return to Custom.
- Start Client video_capture just before the visible Cast line prompt and stop after six seconds. Inspected half-second samples of the 6.34-second solo clip. The orange float gives way to a sun carp rising and dropping out of view after the catch message. This was a timing sample, not a frame-rate test. Visual acceptance remains with the owner.

## V0.2 published privately

Studio Version History showed v16 Published and v7 Previously Published. Open Cloud confirmed PRIVATE on universe 10794421550 after publication. [Open the experience](https://www.roblox.com/games/79412586069118). No invitations or spending. Next owner action is to review the letter and use the private access instructions in GAME.md.

Local recovery file Our Little World V0.2.rbxl is 358812 bytes, SHA256 4754A0F98F4FE1E4FD9880138EEED1173CD393E4F6D7236DD7294BC66639D806. The V0.1 file checksum remained unchanged. Cloud checkpoints 10 (landscape, camera, planting and hill), 11 (animals and fishing) and 13 (decorations and menu) precede the release. Prefer 16 or 7 for recovery. Interim autosaves may include test helpers.

The home clearing was roughly 48 studs in radius. The new trail network spans about 100–110 studs from home, roughly five times the footprint by radius squared. This is an estimate, not a walkable surface survey.

Both Studio clients passed on one server. Temporary Studio scripts used avatar movement, placement requests and displayed native prompts. Player1 planted pumpkin and Player2 planted wheat. They watered and harvested each other's crops, both saw maturity, received food and saw removal. Both observed placement and removal of all three decorations. Player1 petted Clover and fed her the harvest while Player2 caught and released a silver trout. Both walked to the letter and returned. Manual prompt clicks planted and watered daisies on both clients and confirmed Player2's harvest reset the plot.

Earlier runs encountered a seat on the test route, a competing prompt and rate limiting. Adjusted test waypoints, checked visible prompts and spaced requests. Removed FieldTest and FieldGate, verified all four remaining script sources and ran clean solo checks of the cottage, seat, respawn and rejected building and lake placements. No blocking defects seen. Nearby prompts can compete, so approach the intended item. Touch and live two-account joining remain unverified. State is session-only.

Solo Studio play covered the woodland crossing, meadow, farm, pier, hill climb and letter. Saw a pumpkin mature and harvested it, repeated with the original plots, verified all six plant types and removed the three decor types. Tested Clover's pet and feed responses and saw a sun carp rise and release. Fixed B shortcut scope and foliage tint before the candidate. Placement deliberately needs wider clearance for trees and benches.

Additional free Creator Store models in use

- Low Poly Sunflower by luresouls, 10054421156
- Low poly Pumpkin by CarloBloxDev, 4104739112
- low poly wheat by Rafulik7790, 82327343699594
- Low-Poly Mushroom V2 by DinosaurioLOCOOvd0s, 13411585468
- Low Poly Rabbit by Socom004, 9094641861, stripped to anchored visuals
- Low Poly Chicken by Xp0nda, 17183525920
- Low Poly Fish by UhmTex, 4477793948

Rejected carrot 122411949166381 and oversized wheat 86957861460789 before play. Removed imported modules and unused palette. No third-party code in the release candidate.

## V0.1 archive

Version 7 published privately on 25 December 2026. Studio Window > Version History showed Published and Open Cloud returned PRIVATE for universe 10794421550, root place 79412586069118. The local Studio download is Our Little World.rbxl beside this file, 197760 bytes with a Roblox binary header. No public release or invitations. No development work pending. Next owner action is the private invitation in GAME.md.

Studio Server & Clients ran two avatars on one server. A temporary Studio script forced death and used Humanoid MoveTo after both respawned. Player1 moved 9.1 studs and Player2 moved 7.8. Each saw the other, clicked a native planting prompt on a separate bed and saw the opposite flower. The test script was removed and only Gardener and Letter remained before download and publication.

Solo play confirmed the letter text via E, seated state on the jetty, jumping off and walking through the front door. Moved a lantern off the doorway sightline and lowered trees before the integrated test. No known blocking defects. Decorations can be walked through and plants last for the server session. Capacity remains the default 50, with access controlled privately. The hosted two-account join was not tested. The Studio audience panel's Playtest button could not be activated through the embedded web view.

## Free Creator Store models

- Low-Poly Oak Trees Asset Pack by Cliosow, 8556375773
- Low poly pine tree by smartycar23, 5616880673
- Low Poly Flower by Dashon907AK, 16071638063
- Low Poly Rocks by neervu, 14603612772

Inspected in ServerStorage. No third-party scripts found. Meshes are anchored, resized and recolored with collisions disabled. Cottage, furniture, landscape layout and gameplay were made in Studio.
