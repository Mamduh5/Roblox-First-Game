# Our Little World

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
