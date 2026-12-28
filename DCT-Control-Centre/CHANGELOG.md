# Changelog

## 0.3.1

- Extended the power switch to all electrical utility kinds, including generators, transformers, substations, combiners and repeaters.
- Added increased rack PSU ratings and UPS backup duration / charging.
- New electrical equipment is covered after placement, and disabling restores its original settings.

## 0.3.0

- Support DataCenter Tycoon 1.0.3, Steam build 27671594.
- Maintenance off now protects installed consumables and stops new storage failures.
- Added Unlimited distribution capacity under Infrastructure. The shared splitter table controls power, coolant and data.

## 0.2.1

- Removed continuous full-registry blueprint scans while idle. Registry snapshots now run around changed placement previews, with bounded retries for partial pastes.
- Indexed blueprint membership and throttled selection refreshes for large facilities.
- Fixed hold-X rack targeting to trace the buildable channel rather than the room collision box. Physically tested with a populated storage rack.
- Fitted the menu to the current viewport and clamped stale positions after resolution changes.
- Fixed large balance text, wrapped descriptions, waypoint controls, infrastructure scrolling and long blueprint HUD labels. Improved button contrast and blocked opening over a native game menu.
- Checked all 14 pages at 2560x1440 and 1280x720; verified native Storage blueprint capture/removal and preservation of existing objects.

## 0.2.0

- Added Cables & Building and Maintenance menu pages.
- Added custom cable distance in metres and a high-ceiling Unlimited preset.
- Added custom distributor/junction chain depth and a 256-stage Unlimited preset.
- Added optional whole-rack selling using native component removal, native refunds and a verified backup before every batch.
- Added a Maintenance off master switch with original-setting restoration.
- Added exact blueprint-paste tracking, group highlighting and confirmed removal with native refunds. Tracking is limited to the current facility session.
- Fixed rack selling to confirm removal through the native build registry while sold items finish their removal animation.
- Fixed controller selection after map travel by choosing the local controller with a live pawn and matching game state.
- Compared Unreal objects by native address to preserve original settings across multiple Lua wrappers.
- Unwrapped returned UE4SS array parameters when reading the native build registry and highlight components.
- Added Steam library discovery and a mod-only Nexus package requiring official UE4SS 4.0.0.

## 0.1.0

Initial local release: native UMG overlay, money, tokens, progression, movement/camera controls, construction catalog, infrastructure totals and save backups.
