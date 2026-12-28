# Installation

Launch **Data Center Tycoon** through Steam, load a facility while playing alone, and press **INSERT**. **F8** opens Overview. **F9** toggles experimental flying; **F10** toggles experimental noclip. **Ctrl + Shift + M** disables all active modifications.

For rack selling, open **Cables & Building**, enable **Sell entire rack with X**, confirm, close the menu, release X if it was held, then aim at the rack frame and hold X. The game may briefly display its normal component-removal hint before the batch starts. The mod sells components first and confirms each native registry removal before removing the rack.

For blueprint removal, enable **Blueprint group selection** on the **Blueprints** page. Paste a blueprint during this facility session, look at a member of that placement, and press **F7** for a confirmation preview. The page also has buttons to review the selected or latest recorded placement. Groups from before this session are unavailable.

## Version 0.3.1

This release supports Steam build 27671594 of DataCenter Tycoon 1.0.3. For an upgrade, close the game and run the new release installer in place. Open Maintenance to enable supply protection, or Infrastructure to enable Unlimited power capacity.

## Install from a release

1. Close the game.
2. Install the official standard [UE4SS 4.0.0 runtime](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0). Extract its contents beside `AITycoon\Binaries\Win64\AITycoon-Win64-Shipping.exe`, following UE4SS installation guidance. This Nexus archive contains only the mod; it does not download a loader.
3. Extract this release archive to a normal folder and run `Install.ps1` with PowerShell. The installer discovers Steam libraries automatically. Pass `-GamePath 'D:\SteamLibrary\steamapps\common\DataCenter Tycoon'` if automatic discovery is ambiguous.
4. Launch through Steam. All gameplay modifiers start disabled.

The installer validates the full-game executable, Steam build ID and supported loader hashes, creates verified save backups, refuses to replace a different `dwmapi.dll` loader, and preserves existing UE4SS settings and other mod entries.

For manual installation, copy `src\DCTControlCentre` into `AITycoon\Binaries\Win64\ue4ss\Mods`. Add `DCTControlCentre : 1` to `ue4ss\Mods\mods.txt`. In the mod folder create `game-manifest.txt` containing the absolute path to your Steam library's `steamapps\appmanifest_5458740.acf` on one line. Create a `backups` subfolder. The automated installer handles these steps and verifies initial backups.

## Install from source

Run `tools\Fetch-Runtime.ps1` to fetch the official UE4SS 4.0.0 runtime, then `Install.ps1`. The downloaded loader is placed beside the game's shipping executable as documented in [UE4SS installation guidance](https://docs.ue4ss.com/).

## Backups and restore

Automatic and manual backups are in the installed mod's `backups` folder. Installer backups include all existing `.sav` files. Runtime backups include full-game `DCT_*.sav` files. Demo saves are not changed.

To restore, close the game and run:

```powershell
.\Restore-Backup.ps1 -BackupPath 'D:\path\to\timestamp-DCT_slot.sav'
```

The script asks you to type `RESTORE`, verifies the GVAS header, preserves the current save in a separate `.bak` file, and verifies the copied bytes. Steam Cloud can subsequently synchronize saves, so verify the intended slot in the game's load menu.

## Settings

Edit `settings.ini` in the installed mod folder while the game is closed. Shortcut values are Windows virtual key codes; `0` disables a shortcut. Default codes are INSERT `45`, F8 `119`, F9 `120`, F10 `121`. Menu scaling and dragging update this file automatically. Refresh intervals are clamped to 500–5000 ms.

## Disable or recover

Close the game and run `Uninstall.ps1`. It disables this mod's entry while preserving backups and the shared UE4SS loader. To bypass UE4SS for a launch, use its documented `--disable-ue4ss` argument. Do not delete a shared loader if other mods use it.

