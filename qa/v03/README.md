# Build Our Home QA

Use Studio MCP. Check the Studio ID, mode and file before each installation. Use a disposable local copy of the V0.3 binary with PlaceId and GameId both zero. Never insert fixtures in an online place. No Studio access to production data stores is needed.

## Multiplayer

Pass run.luau as Edit execute_luau code. Poll `return workspace:GetAttribute("OLWResult")` for JSON. This is the V0.2 qa/run.luau harness adapted for the V0.3 controls. The server resets avatars through TestService, assigns roles, coordinates checkpoints and records the world. Client scripts walk with Humanoid movement and use VirtualInput to operate the actual belt, menus, world targets, fishing rod and interaction keys. There are no inventory grants or direct calls to gameplay remotes in this scenario. A timeout, missing client or failure is a failed run. Studio may take over a minute to start its simulation processes.

## Restoration

On a fresh copy in Edit, temporarily replace the Gardener bootstrap source with restore.luau. Set its Fixture string attribute to the decoded result's snapshot string. Start solo Play and read `return workspace:GetAttribute("Restored")` on Server. The fixture substitutes a JSON round-trip store for the live service. It tests lease contention and stale writes and runs normal restore functions before the first player joins. Studio still uses its normal scripts to generate the home, plants, inventory, shared chest and animals. Inspect the restored scene. Stop Play, restore the original Gardener source, remove Fixture and verify cleanup.

## Separate checks

Run rejections.luau in the Client context of a fresh solo Play after spawn. These direct request checks are negative tests and carry no gameplay acceptance credit. Review screenshots and gameplay video independently. Do not save test scripts, receipts, QA remotes or fixture attributes into a release.
