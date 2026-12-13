# DCT-Control-Centre---Mod-menu
DCT Control Centre — Trainer &amp; Building Tools Take control of your datacenter with a clean in-game menu for money, progression, construction and maintenance. Press INSERT to open the Control Centre and enable the tools you want. Features include: - Money and progression: Add money, set your balance, enable an infinite-money floor, add tokens

Description:
DCT Control Centre brings money, progression and building tools together in a native in-game menu for DataCenter Tycoon. Press INSERT while playing alone to open it, then enable the controls you want. All gameplay modifiers start disabled.

Version 0.2.1 removes expensive idle blueprint scans, fixes hold-X rack targeting, and improves menu scaling and text layout. The performance change addresses measured mod-induced stalls; the game's simulation and graphics load still affect performance.

Installation instructions
1. Close DataCenter Tycoon.

2. Install the official standard UE4SS 4.0.0 runtime beside AITycoon\Binaries\Win64\AITycoon-Win64-Shipping.exe, following the runtime's installation instructions.

3. Download this mod and extract its ZIP into a normal folder.

4. Run the included Install.ps1 using PowerShell. The installer finds Steam libraries, checks the supported game build and runtime, and creates verified save backups. Full manual instructions are included in INSTALLATION.md.

5. Launch the game through Steam, load a facility in solo play, and press INSERT.

This download contains the mod only. UE4SS must be installed separately; the mod installer does not download executable files.

Main features

Money and progression: Add custom amounts, set an exact balance, maintain an infinite-money floor, add tokens, and advance company levels using the game's progression thresholds.

Cable length: Enter a custom distance in metres or use Unlimited, which applies a 10,000 km ceiling. Normal routing and cable capacity rules remain in effect.

Distributor and junction chains: Choose a custom depth from 1 to 256 stages, or use the 256-stage Unlimited preset. Physical sockets and equipment throughput remain native.

Sell entire racks: Enable Sell entire rack with X on the Cables & Building page, close the menu, aim at the rack frame, and hold X. Installed components sell first, followed by the rack, using the game's removal and refund system.

Maintenance off: Disable new random device breakdowns, rack outages, drive failures and cable damage, and extend filter/cooling-loop wear intervals. Existing faults still require normal repairs. Disabling the switch restores the original settings.

Blueprint group removal: Enable Blueprint group selection, paste a blueprint, then look at an object in that placement. The group highlights; press F7 to review and confirm removal of the entire placement, including installed rack hardware. Groups are tracked only for the current facility session; older and previous-session placements are unavailable.

Player and camera controls: Adjust movement speed and field of view. Experimental flying, noclip, simulation speed and waypoint controls are also included.

Facility tools: Browse the construction catalog, use the free-construction toggle, view native statistics, and scan aggregate power, cooling and rack metrics.

Save protection: Create verified backups manually, before the first gameplay change in a facility session, and before each whole-rack or blueprint sale batch.

Shortcuts: INSERT opens/closes the menu; F8 opens Overview; F7 previews a selected blueprint group; F9 toggles experimental flying; F10 toggles experimental noclip; Ctrl + Shift + M disables active modifiers.

Before major changes: Save through the game first. Backups copy the latest on-disk save and do not include unsaved changes. Disabling a modifier does not reverse money, progression, purchases or completed sales. A bulk sale stops if the game rejects a step; sales already completed remain sold. Restore instructions and Restore-Backup.ps1 are included.

Requirements

Windows Steam full version of DataCenter Tycoon, app 5458740.

Supported Steam build: 27299738. Gameplay changes are blocked on other build IDs.
Official standard UE4SS 4.0.0.

Solo play with local host authority and exactly one player. Multiplayer is unsupported.

Only the full game listed above is supported. Extreme cable/chain configurations, unusual blueprint layouts and long-duration stress behavior have not been fully validated. See TESTING.md for the checks completed for this release.

Shout outs

Thanks to the DataCenter Tycoon developers and the UE4SS contributors whose work makes this integration possible.

This mod's code, interface and page description were developed with OpenAI Codex. Generative AI was used in creating the mod and this description. This is an unofficial community mod.
