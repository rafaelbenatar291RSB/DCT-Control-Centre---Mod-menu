# Runtime validation

## Version 0.3.1 power expansion

On Steam build 27671594 the power switch covered 91 electrical actors in the test company. After the native simulation updated, both substations, nine large transformers and six microreactors reported 100,000,000 kW of effective capacity. A temporary native UPS actor verified its backup duration and charging override. Every captured actor rating, PSU rating, UPS setting and splitter tier restored on disable. All four native checks passed. The updated native layout harness again reported zero warnings across all 14 pages. Newly created electrical actors and independent maintenance / power restoration passed isolated logic tests.

## Version 0.3.0 on game 1.0.3

Live checks used an isolated company on Steam build 27671594. With maintenance off, salt bags, water cartridges, reverse-osmosis membranes and cooling tower fill packs stayed full across 100 samples over 133 game seconds. None of the 48 storage racks opened a new drive repair during that interval. Existing repair jobs were preserved. All four supply levels fell again after normal maintenance resumed.

The native splitter ratings changed from 20, 50, 200 and 400 to 100,000,000, then restored. Under the same temporary test load the distributor network reported 78 held-back racks with normal limits and zero with the override. Peak reported demand was 4,712 kW at a power distributor and 708 kW at a power junction. Test load settings were restored.

All 18 general runtime checks passed. The 14-page native layout check reported zero warnings at the test resolution. The isolated logic checks covered independent disable, discovery of newly installed supplies, no refill while a cartridge was removed, and original-value restoration. Layout bounds passed for 144 viewport, scale, and position combinations. No UPS was installed in this test company.

## Version 0.2.1 performance and layout checks

The large ModChk facility contained 714 registered objects after the user's six Storage pastes. The previous watcher performed 74 full registry scans in 15 seconds, averaging 95.230 ms each (171 ms p95, 191 ms maximum). The updated watcher performed zero idle registry scans in the equivalent 15-second run. This removes a measured mod-induced stall; it is not a universal FPS guarantee for every facility or graphics configuration. Raw game-delta samples did not reliably include those stalls and are not used to claim an FPS percentage.

After the optimization, the native UI placed the user's Storage blueprint (85 objects / 18 links). Tracking captured exactly 85 new objects; F7 displayed the complete removal preview, and the production timer removed all 85 with a $12,024,200 native refund. Every one of the 714 pre-existing registry entries was preserved. Six scans occurred around changing preview/placement states, one final scan followed the completed status change, and a subsequent 10-second steady idle check recorded zero scans. Evidence: `investigation/blueprint-optimized-results.txt`, `investigation/performance-before.txt`, `investigation/performance-after.txt`.

The user physically held X on a populated Storage S2 rack after the buildable trace correction and confirmed that the whole rack sold. Native logs confirm all eight components plus the rack sold for $1,469,000. No synthetic money grant is used by bulk sales.

All 14 native menu pages completed layout audits at both 2560x1440 and 1280x720 with zero page-build errors, detected text-height overflows or same-parent control intersections. Inspection covered the full $19.8-billion balance and the blueprint selection HUD. The original display resolution/mode was restored. Another 144 isolated viewport/DPI/scale/stale-position cases passed. These checks cover the tested layouts, not every possible string, display setting or game notification.

The isolated construction and blueprint logic tests also pass, including zero idle/repeated-preview scans and bounded incomplete-placement retries. Test code and development key bindings are excluded from the release archive.

## Version 0.2 checks

The new construction/maintenance harness in `tests/BuildingRuntime.lua` completed **9 checks: 9 passed, 0 failed** on the isolated **ModChk** clone on 12 December 2026. The clone was made after the user's additional ModLab play, preserving that progress. Coverage includes custom/unlimited cable length and chain depth with exact restoration, invalid inputs, maintenance flags and wear intervals with exact restoration, updated menu pages, safe look traces, native whole-rack selling, and emergency stop. A populated tier-5 rack and all **10 components** sold with a **$404,000 native refund**, with no duplicate refund on a subsequent step.

Observed native defaults were 20 metres of cable, 5 splitter stages, and 40/32-minute filter/loop wear intervals. The maintenance master and four incident flags were true before testing, false while enabled, and restored afterward. These checks establish native settings and restoration; long-duration prevention of every incident and long-distance cable/deep-chain stress behavior remain unverified.

The real native blueprint UI placed an 80-piece / 24-link blueprint on ModChk. The tracker captured exactly 80 new registered objects; the group outline and removal HUD displayed, and F7 opened the confirmation. Clicking Confirm ran the production timed removal path, sold all 80 objects with a **$2,293,470 native refund**, and preserved every pre-existing registry entry. Attached cables were cleaned up by native removal. Evidence is recorded in `investigation/blueprint-results.txt` and `artifacts/blueprint-group-highlight.png`. This validates one blueprint layout; large and unusual attachment layouts remain experimental.

The 18-check baseline was repeated on ModChk after the 0.2 changes: **18 passed, 0 failed**. The construction harness also repeated successfully: **9 passed, 0 failed**. Results are in `investigation/runtime-results-v02.txt` and `investigation/building-results.txt`.

Isolated logic tests in `tests/BuildingLogic.lua` and `tests/BlueprintLogic.lua` passed. They exercise multiple wrappers of the same object, restoration, slot mismatches, rejected native removal, session changes, hold/release timing and menu guards, exact blueprint membership, child-before-parent ordering, added rack hardware, changed-preview rejection, preservation of neighboring objects, backups and duplicate-refund prevention. Physical hold-X verification followed in 0.2.1 as described above.

## Version 0.1 baseline

Tests were performed on a separately cloned **ModLab** save. Original user saves were backed up before installing the loader and were not used for gameplay mutations.

The development harness in `tests/Runtime.lua` completed **18 checks: 18 passed, 0 failed** on 12 December 2026. It checks live native values, not just button existence. Coverage includes money read-back, exact balance notifications, numeric validation, tokens, progression thresholds, reversible settings, noncompounding speed multipliers, infinite-money replenishment, construction price restoration, native teleport, infrastructure metrics, every menu page, the build guard, and emergency stop. Results are recorded in `investigation/runtime-results.txt`.

Manual UI checks passed for INSERT opening/closing, sidebar navigation, custom numeric entry and balance confirmation. The native HUD reflected a custom balance of 7,654,321. A cold launch succeeded, and ModLab loaded saved money and progression correctly. All five original save files were compared against their initial backups and remained byte-for-byte unchanged.

The catalog page constructed successfully with 135 real registry entries, and all catalog costs restored after toggling free construction. End-to-end object placement and free purchase charging have not yet been verified. Search, long mouse drags and resize gestures still require further manual testing; an automated drag attempt did not establish that dragging works reliably.

## Limits of testing

Long-duration stress testing, very large facilities, multiplayer join transitions and every possible screen resolution remain unverified. Fly/noclip and accelerated simulation remain experimental; their native state changes and restoration passed, but sustained movement and large-facility stability were not established. The solo-session guard is implemented, but this release does not claim multiplayer compatibility.

The broad original roadmap is not marked complete. Features without an implemented and tested adapter remain unavailable in the UI.

