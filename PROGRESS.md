# Our Little World

## V0.3.1 · Thai Localization, Cozy UX & Gameplay Feel

**Saved to Roblox Cloud as Version 21** on 25 December 2026 at ~17:49 Bangkok time on place `79412586069118` (universe `10794421550`), ready for the owner to publish in Studio (`File > Publish to Roblox` / `Alt+P`). **Published V0.3 version 19** remains untouched until publication. Open Cloud `GET /cloud/v2/universes/10794421550` currently reports `"visibility": "PUBLIC"` (updated `10:00:35Z` during owner playtesting prior to V0.3.1 handoff; `universe:write` and `universe-places:write` scopes are disabled, so no permission expansion or desktop automation was used). Started ~17:06 Bangkok time, completed ~17:50 Bangkok time (~44 minutes elapsed).

Local recovery file and SHA-256 verification:

- [Clean V0.3.1 snapshot](Our%20Little%20World%20V0.3.1.rbxl) · 399,525 bytes · `9FB0C03375D8753DE265CA7D551FB065192A0EE8AAC42D101A7D0915873D6ED2`
- [Preserved V0.3 baseline](Our%20Little%20World%20V0.3.rbxl) · unchanged · `3AA6C644A6C0744CD8613E21F286DF845D1D2796DD65A60069A1218B32891C07`

### Usability, Thai localization and gameplay feel changes

- **Centralized Thai localization (`src/Locale.luau` → `ReplicatedStorage.Locale`, `src/Book.luau`)**: Thai (`th`) is now the default language across hotbar, bag, crafting, shared storage, guide, contextual hints, placement errors, toasts, proximity prompts (doors, gates, chest, watering, harvesting, pet/follow/stay, feed, hill letter), animal/bobber captions, save statuses, and all 14 Waymarks location signs. Stable internal IDs, attributes, remote verbs, DataStore `OLW_Homestead_03` / key `OurHome` v1 schema, and the owner's editable personal message (`I wanted to make a little world for us.`) are preserved untouched. English fallback is available live via the topbar `ไทย / EN` button.
- **Cozy UI overhaul (`src/Letter.luau`, `src/Aim.luau`)**:
  - **Hotbar**: Distinct honey-gold `UIStroke` + top accent bar on selected tool, full Thai labels (`ขวาน`, `อีเต้อ`, `เก็บเกี่ยว`, `รดน้ำ`, `เบ็ดตกปลา`, `รื้อเก็บ`), separate warm colors for `กระเป๋า` and `ประดิษฐ์`, and keyboard badges auto-hidden when `UserInputService.PreferredInput == Touch`.
  - **Topbar supply strip (`CozyTopBar`)**: Live `ไม้`, `หิน`, `ดอกไม้` counts + `ไทย/EN` toggle + ambient birds audio toggle `♪`, placed cleanly in the open topbar center above Chat and PlayerList without shifting `FieldBook` inset coordinates.
  - **Categorized Bag, Crafting & Shared Storage**: Items grouped into `โครงสร้างบ้านและรั้ว`, `ของตกแต่งและโต๊ะอาหาร`, `เมล็ดพันธุ์`, and `วัตถุดิบและผลผลิต` with color swatches. Crafting shows green `✓ ทำได้` badges, recipe output counts, color-coded ingredient checks (`✓` mint vs `×` coral with missing counts), and muted unavailable buttons. Bag shows clean Use/Share actions without crafting clutter. Shared storage dims empty transfer buttons and updates list/detail buttons **in place** so simultaneous two-player chest activity never destroys buttons mid-click.
  - **Contextual ActionStrip & Hint**: Full-width color-coded Thai hint bar (mint ready, coral blocked/bite, gold warning) plus docked `กำลังถือ: ... (เหลือ N)` pill, clickable `หมุน · R`, `วาง` (touch/pinned), and `เก็บมือ · X` buttons with zero overlap. Clicking the hint bar during a fishing bite reels in directly.
- **Gameplay feel & atmosphere (`src/Tools.luau`, `src/Fields.luau`, `src/Build.luau`, `src/Life.luau`, `src/World.luau`)**:
  - **Woodcutting & Mining**: Faster tool swings (`0.06s` windup / `0.145s` impact), official free ProSoundEffects audio (`9120893061` wood chop, `9120842734` log drop, `9118622414` rock strike), Hit-1 tree wobble + leaf shower, Hit-2 detached falling-tree animation clone + wood/leaf burst, Hit-1 rock jolt + sparks, Hit-2 rock shatter debris + ripple, and floating `+24 ไม้` / `+14 หิน` gain popups.
  - **Farming**: Spout water-droplet stream + ground splash ripples on watering, bouncy growth-stage transitions, clear `💧` (needs water) and golden shimmer `✨` (ripe) world cues, and harvest petal bursts.
  - **Construction & Furniture**: Smoothly interpolated preview pivots with `Highlight` outline (mint valid / coral invalid), golden highlight settle flash + dust burst + wood/stone placement sound, door/gate wooden latch tap, and gentle rising warm steam on `Supper` and `Brunch` meal tables.
  - **Fishing & Animals**: Smooth 16-step cast with curved slack line that pulls taut on bite, expanding water ripples + bite splash SFX (`9117940486`) + chime (`9120750072`), smooth 20-step reel arc; animals tick at `0.04s` with smooth rotation `Lerp`, `4.2`-stud personal space (preventing player overlap), soft corner slide to reduce fence snagging, rising pink heart (`♥`) bursts on pet/feed, and higher Thai reaction captions (`5.0` studs).
  - **Ambient audio**: Gentle looping forest birds (`9116971178`, vol `0.09`, Audio API `AudioPlayer -> AudioDeviceOutput`), toggleable via `♪`.
- **Tuning adjustments (preserving starter supplies, resource yields, and recipe costs)**:
  - Gathering reach `15 → 17` studs, watering reach `13 → 15` studs, aim ground snap `1.8 → 2.6` studs (reduces missed clicks / "move closer" friction).
  - Action cooldown `0.16s → 0.14s`; tool impact timing `0.20s → 0.145s`.
  - Crop growth `5.5s → 5.0s`, tree growth `10s → 8.5s`; wild regrowth `42s → 35s` (flowers), `105s → 85s` (trees/rocks).
  - Fishing cast range `45 → 50` studs, bite wait `2.3–4.1s → 1.6–3.2s`, bite window `9s → 10s`.
  - Build slope tolerance `1.45 → 1.65` (floors), `0.90 → 1.15` (other) — strictly more permissive, preserving 100% of existing saves.
  - Animal follow distance `3.1 → 4.2` studs, max follow radius `50 → 65` studs, prompt cooldown `0.55s → 0.40s`.

### Verification and evidence

- **2-client scripted multiplayer regression ([qa/v031/result.json](qa/v031/result.json))**: **PASS** (`status: "PASS"`, `native: "Enum.TestRunStatus.Pass"`, `Player1: 12`, `Player2: 12`) on a clean disposable copy using unmodified `qa/v03/run.luau` VirtualInput flows. An initial run exposed a real co-op UI race where concurrent `chest.AttributeChanged` redraws destroyed `Pack.List`/`Pack.Details` buttons mid-click; refactoring `Letter.luau` to update buttons in place resolved it cleanly and the rerun passed all 12 synchronized steps (respawn, chopping, mining, floor/wall/door/roof crafting & building, shared storage give/take, cabin entry, wildflower gathering, planting/watering/growth/harvesting, fishing, animal feeding/following/staying, lantern salvage/reuse, and Sunset Hill letter).
- **V0.3 → V0.3.1 isolated save compatibility ([qa/v031/restored.json](qa/v031/restored.json))**: **PASS** (`lease`, `build`, `chest`, `bags`, `plants`, `animals` all `PASS`) restoring the original V0.3 production-format snapshot from `qa/v03/result.json` with lease contention and stale-writer checks on a clean local copy.
- **Security / rejection checks ([qa/v031/rejections.json](qa/v031/rejections.json))**: **PASS** (14/14 checks passed, zero console errors).
- **Connected online place smoke test**: After syncing all 10 updated/new scripts and 14 Thai signs to place `79412586069118` and confirming zero test helpers, a solo Play smoke test passed spawn, Thai HUD verification, Studio-only offline save guard (`โหมด Studio • ไม่บันทึกถาวร`), tree chopping (`Wood 2 → 26`), floor crafting & placement (`Wood 26 → 22`), and zero console warnings/errors before saving Cloud Version 21.
- **Visual inspection ([qa/v031/views/](qa/v031/views/))**: Inspected rendered screenshots of `home_hud.jpg`, `make_th.jpg`, `bag_th.jpg`, `share_th.jpg`, `guide_th.jpg`, `axe_selected.jpg`, and `build_hud.jpg` against V0.3 baselines in `qa/v03/views/`. Visual review caught and fixed three defects before save: topbar chat overlap (moved `Supplies` to `CozyTopBar`), missing `✗` glyph (replaced with `×`), and missing `↻` glyph plus alphabetical `ActionStrip` order (removed `↻` and added explicit `LayoutOrder`). Limitation: Studio's backgrounded Direct3D viewport rendered white behind 2D overlays during MCP `screen_capture` (including Edit ViewSelector 3D geometry), so 2D Thai typography, layout, color contrast, and zero-clipping were visually verified in `qa/v031/views/`, while 3D runtime effects/particles/audio were verified structurally, via `AudioPlayer.IsReady`, zero console errors, and full 2-client gameplay execution. Physical mobile/touch hardware and live cloud publication remain for final owner playtest.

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
