# Our Little World

Start at the cottage. Facing the front door, go left for Minnow Lake, right for the windmill, or around the cottage for the woodland and bridge. Turn around at spawn and follow the sign for the meadow and Sunset Hill. Walk onto a bench to sit and jump to stand. The cottage pond is shallow scenery. The larger western lake uses terrain water.

## V0.2 controls

- Tap Garden or press B. Select Daisy, Sunflower, Wheat, Pumpkin, Cherry or Pine and tap clear level grass within 16 studs. Trees need extra room. Tap the selected tool again to put it away. Seeds are unlimited.
- On the ten original plots, use E or tap to plant a daisy. Water a new plant, watch it grow for about six seconds and harvest. Either player can help. Wheat and pumpkin harvests provide snacks.
- Use E to pet a rabbit or chicken and F to feed it. Tap the prompts on touch devices. Free snacks are available when you have no crops. On the western pier cast from either rod and stay nearby to see the catch released.
- Place a bench, lantern or flowerpot like a seed. Benches face you. Pick Remove and tap the base of your own item. Stand up before removing a seat. Up to 64 items can exist, including 16 decorations at most. Free planting stops at 54 to leave space for the home plots. Everything resets when the server ends.
- Look for the envelope under the hilltop pergola. Tap the card to fold it or walk away.

## Learn the project

- Workspace contains the handmade scene, SpawnLocation, native Seats and Garden soil prompts.
- StarterPlayer > StarterPlayerScripts > Letter owns the picker, click and tap handling, and private sunset card. Edit the message string near the top, test and publish privately again. ClearView hides obstructing tree models locally.
- ReplicatedStorage > GardenAction carries a choice and point to ServerScriptService > Gardener. It checks the living avatar, reach, cooldown, terrain, line of sight, spacing and limits. Server templates supply the models. Growth, watering and harvesting run on the server. Roblox replicates Workspace > Growing to everyone.
- ServerScriptService > Countryside moves four animals and handles native prompts, snacks, two independent fishing rods and the catch animations. Neither script needs a database.

## Acceptance

Use Studio Server & Clients with two players. Both must spawn, see one another, move and plant. Cross-water and harvest, check the shared results and try simultaneous fishing and feeding. Inspect decorations, meshes, seats, the cottage doorway and hill letter in play. Verify restricted publication separately. No join or interaction blockers are acceptable.

## Play together

Keep visibility private. In Studio use File > Manage Audience > Invite early testers > Invite. Select only your wife's eligible account, then choose Invite yourself. Roblox may require age checks or Trusted Friend status. She should accept the preview invitation. Open https://www.roblox.com/games/79412586069118 first, then have her use Join on your Roblox profile when available. Check that both names appear in one player list. A link alone grants no access.

For a local preview, open the backup in Studio, choose Server & Clients, set 2 and press F7. Wait for both player windows. Switch between them to try the shared garden. Use End Session to stop.
