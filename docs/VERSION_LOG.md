# QBES Version Log

## Format
- Date:
- Feature:
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes:

## Usage Notes
- Log milestone checkpoints and handoff-relevant feature completions here.
- Use this file to map work on the MASK QBES module to Git history and `.qbes-checkpoints` snapshots.
- Record stable release promotions created by `stable_cut.ps1`.

## Entries
- Date: 2026-03-29
- Feature: Bumped the public prototype to `v1.7` and rolled in the latest prep-screen polish plus runtime QA cleanup.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.7.html`; Electron semver set to `1.7.0`; Windows executable naming now targets `QBES Battle Prototype v1.7.exe`; shipped the prep-screen panel rebalance, floating `+` / `-` equip badges, portrait-corner tooltip placement, heavy-attack routing fix, externalized SFX assets, and the completed scoped QA/runtime hardening pass.

- Date: 2026-03-27
- Feature: Refined the `v1.6` prep-screen loadout UI and wired cut-in / VO assets for Alex, Kaia, and Felix.
- Git commit:
- Checkpoint ID: `v0005`
- Stable cut:
- Notes: Prep screen now supports live `+` / `-` loadout swapping with the shared tooltip moved onto the portrait frame, rebalanced selected/known power panels, and updated power-card presentation; Alex, Kaia, and Felix now use local cut-in art and voice lines through the shared cut-in system; Kaia's display name is now `Kaia's Pyrotechnics`.

- Date: 2026-03-27
- Feature: Added the animated Myra idle sheet and the new `Noor's Focus` cooldown power to the live `v1.6` prototype.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Source now uses `assets/myra-idle-sprite-animation.png` for the 29-frame idle loop; `Noor's Focus` fills power slot 4 with local cut-in/VO assets, applies `+1 RAM` on successful attack/defense checks until the next player turn, and uses the new generic cooldown overlay/state flow in the battle powers menu.

- Date: 2026-03-26
- Feature: Bumped the public prototype to `v1.6` and rolled in the prep-screen flow, new power assets, `Jaylen's Gambit`, and the in-battle powers-menu layout fix.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.6.html`; Electron semver set to `1.6.0`; Windows executable naming now targets `QBES Battle Prototype v1.6.exe`; prep flow now uses local MASK art/audio assets; battle powers now include `Jaylen's Gambit`; powers hover text now renders as a popup above the menu so the 4-slot powers submenu stays inside the HUD frame.

- Date: 2026-03-26
- Feature: Bumped the public prototype to `v1.5` and rolled in the latest UX polish for startup scaling and battle-menu hover guidance.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.5.html`; Electron semver set to `1.5.0`; Windows executable naming now targets `QBES Battle Prototype v1.5.exe`; startup now hides the game until initial scaling is applied; battle action and power buttons now show hover descriptions for Light Attack, Heavy Attack, Proxy Call, and Heal.

- Date: 2026-03-25
- Feature: Preserved the tested `v1.3` build as a checkpoint and stable snapshot, then bumped public prototype naming to `v1.4`.
- Git commit:
- Checkpoint ID: `v0004`
- Stable cut: `stable-0002`
- Notes: Pre-bump packaged-build archive saved to `.stable-releases/archives/QBES_Battle_Prototype_v1.3_build_2026-03-25.zip`; primary HTML renamed to `QBES_Battle_Prototype_v1.4.html`; Electron semver set to `1.4.0`; Windows executable naming now targets `QBES Battle Prototype v1.4.exe`.

- Date: 2026-03-25
- Feature: Refreshed the Myra and Void sprite asset set in the `v1.3` prototype and tuned Myra's power-idle presentation after live testing.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Source now uses local transparent PNG assets for Myra idle, attack, defense, hit, and power-idle states plus the corrected Void idle sprite; Myra power-idle was resized and lowered in the live `v1.3` prototype to match the tested composition.

- Date: 2026-03-25
- Feature: Replaced the battle background with the new skyline art, flipped it horizontally, and enlarged enemy turn-order markers in the `v1.3` prototype.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Battle background now loads from `assets/battle-background-skyline.png` for both source and Electron packaging; enemy-number badges in the turn tracker were increased in size for clearer `Void-1` / `Void-2` identification.

- Date: 2026-03-25
- Feature: Smoothed transient battle popups and removed slanted button framing across the `v1.3` prototype UI.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Main battle and answer buttons now render as straight neon-bordered rectangles; transient popup text now fades in and out for less jarring combat/question transitions.

- Date: 2026-03-25
- Feature: Bumped public QBES prototype version to `v1.3` and preserved the pre-bump `v1.2` project as a compressed backup.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.3.html`; Electron semver set to `1.3.0`; Windows executable naming now targets `QBES Battle Prototype v1.3.exe`; compressed `v1.2` project archive saved to `.stable-releases/archives/QBES_Demo_v1.2_project_2026-03-25.zip`.

- Date: 2026-03-25
- Feature: Bumped public QBES prototype version to `v1.2` after UI / UX flow updates.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.2.html`; Electron semver set to `1.2.0`; Windows executable naming now targets `QBES Battle Prototype v1.2.exe`.

- Date: 2026-03-25
- Feature: Introduced public file-version naming for the playable QBES prototype.
- Git commit:
- Checkpoint ID:
- Stable cut:
- Notes: Primary HTML renamed to `QBES_Battle_Prototype_v1.1.html`; Electron semver set to `1.1.0`; Windows executable naming now targets `QBES Battle Prototype v1.1.exe`.
