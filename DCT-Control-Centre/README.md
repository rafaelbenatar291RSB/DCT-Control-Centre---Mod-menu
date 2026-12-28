# DCT Control Centre

A native Unreal UMG mod menu for **Data Center Tycoon**, Steam app **5458740**. Press **INSERT** in the game to open it.

Version 0.3.1 supports DataCenter Tycoon 1.0.3 (Steam build 27671594), keeps maintenance supplies stocked, and adds an unlimited power capacity switch for generation, transformers, substations, splitters, rack PSUs and UPS backup.

## Included

- Add custom money, six quick-add amounts, set an exact balance, and maintain an infinite-money floor.
- Add tokens through the game's native storage system.
- Advance company levels using the installed progression catalog's actual XP thresholds.
- Adjust movement speed, camera FOV and simulation speed, with restoration of original values.
- Experimental fly and noclip controls; save a waypoint, teleport and return.
- Browse the game's construction catalog and start normal placement sessions.
- Temporarily make construction catalog purchases free, with original prices restored on disable.
- Set cable length in metres or use the Unlimited preset (10,000 km ceiling).
- Set distributor/junction chain depth from 1â€“256 stages, or use Unlimited (256 stages).
- Enable holding X on a rack frame to sell all matched components, then the rack, through native removal and refund rules. A fresh disk backup precedes each batch.
- Enable **Maintenance off** to keep installed salt bags, filter cartridges, membranes and cooling packs full and prevent new equipment, drive and cable failures. Existing faults need normal repairs. Turning the switch off resumes wear from the current supply level.
- Enable **Unlimited power capacity** under **Infrastructure** to raise all four splitter tiers from 20–400 kW to 100,000,000 kW. The game shares these tiers with coolant and data splitters. Generators, transformers, substations and other electrical utility ratings are raised to 100,000,000 kW. Rack PSUs support 100,000,000 W, and UPS backup duration is extended to 1,000,000,000 seconds with faster charging.
- Track new blueprint pastes during the current facility session. Enable group selection, look at a tracked object, and press **F7** to review removal of its entire placement, including installed rack hardware. Groups clear on leaving the facility; older placements cannot be identified reliably.
- Read native balance, revenue, expenses, power, cooling and rack statistics.
- Scan aggregate infrastructure metrics for capacity problems.
- Copy and verify save backups before the first change in each facility session, plus manual backups.
- Dark interface with sidebar navigation, search, confirmations, logs and scaling. Dragging and resizing are experimental.

All gameplay modifications start disabled. Mutation controls require a supported build, local host authority and exactly one player. They stop when another player joins or the facility session changes. No multiplayer permission or anti-cheat bypass is included.

## Compatibility

Developed against installed Steam build **27671594**, using [UE4SS 4.0.0](https://docs.ue4ss.com/). The runtime build guard refuses gameplay changes on other Steam build IDs. The Unity game **Data Center** (4170200) and the Tycoon demo (5458960) are different installations and are not targeted.

See [INSTALLATION.md](INSTALLATION.md), [FEATURES.md](FEATURES.md), and [TESTING.md](TESTING.md).

## Project layout

`src/DCTControlCentre/Scripts` contains Lua modules for integration, features, save protection, configuration, logging and native UMG UI. `tests/Runtime.lua` is a development harness for an isolated test save. `investigation` holds local discovery evidence; large reflection dumps and personal saves are excluded from Git and release packages.

## Limits

The scanner currently measures facility totals; it does not diagnose individual water loops, cables or network links. Free construction affects the construction registry, not every separate hardware shop. Level changes update level and XP; facility expansion remains a normal purchase, and skipped level reward money is not granted. Tokens respect native storage limits.

Money, tokens, progression and objects placed in the world can persist in saves. Disabling a toggle restores reversible runtime settings; it does not undo those persistent changes. Backups copy the latest on-disk save, not unsaved in-memory work. Save through the game before major changes.

Hot reload during active modifications is not supported. Disable all modifications and restart the game when updating the mod.

