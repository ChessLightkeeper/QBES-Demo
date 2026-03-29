# QBES QA Target List

This document is the runtime issue backlog for the current QBES Electron prototype.
Items are ordered by severity and player risk, and they are intended to be fixed one at a time.
This document is separate from `docs/QA_CHECKLIST.md`, which remains the release/readiness checklist.

## Review Scope

- Runtime-only review of the current `v1.7` codebase.
- Requested scope:
  - [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
  - [electron/main.js](../electron/main.js)
  - [electron/preload.js](../electron/preload.js)
  - [package.json](../package.json)
  - packaged runtime coupling risks directly tied to the Electron app
- Review method:
  - read-only QA pass across the main runtime surface
  - focused follow-up QA pass across remaining Electron/package/media coupling areas
- QA agents were instructed to report findings only and not fix code.

## Open Targets

- No open runtime QA targets remain from the current scoped review.

## Deferred / Remaining Review Areas

- The requested runtime-only review scope has been covered by two read-only QA passes.
- No additional unreviewed code areas remain inside the requested scope at this time.
- Packaged EXE behavior still benefits from manual playtesting, but that is validation work rather than additional static code-review scope.

## Completed Targets

### QA-010: Monolithic HTML still embeds large base64 SFX payloads
Severity: Medium
Status: Completed
Area: Packaging
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html), [assets/sfx](../assets/sfx)
Problem: The runtime HTML still contained large embedded base64 audio blobs instead of externalized assets.
Why It Matters: This increased renderer parse/startup cost, reduced asset-level caching, and made the main runtime file harder to maintain safely.
Acceptance Check: Large audio payloads are externalized into packaged assets so the runtime HTML no longer bears large embedded media blobs.
Notes: Resolved by extracting 13 embedded SFX payloads into packaged `assets/sfx/*.mp3` files and rewriting the runtime audio tags to load those files directly.

### QA-006: Runtime UI still contains mojibake and encoding defects
Severity: Low
Status: Completed
Area: UI
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: Visible mojibake artifacts and broken Unicode remained in shipped UI strings.
Why It Matters: These defects lowered presentation quality and made the prototype feel less stable, even when logic was functioning correctly.
Acceptance Check: All shipped runtime strings render cleanly with intended punctuation and no encoding artifacts in the Electron build.
Notes: Resolved by normalizing menu labels, control text, fullscreen labels, cooldown lock text, and question labels to stable ASCII-safe strings.

### QA-008: External URL handoff is not restricted
Severity: High
Status: Completed
Area: Electron Runtime
Files: [electron/main.js](../electron/main.js)
Problem: The Electron shell forwarded popup URLs directly to the OS without a scheme allowlist.
Why It Matters: Any unexpected or malicious popup URL could invoke the operating system with a non-http(s) protocol, which was broader permission than the app needed.
Acceptance Check: External URL handling only allows explicitly approved schemes and rejects unsupported or unsafe protocols before handing them to the OS.
Notes: Resolved by adding URL parsing and an explicit `http` / `https` allowlist before calling `shell.openExternal(...)`.

### QA-007: Hard-coded versioned entry-file coupling is brittle
Severity: High
Status: Completed
Area: Packaging
Files: [package.json](../package.json), [electron/main.js](../electron/main.js), [electron/qbes-runtime.js](../electron/qbes-runtime.js), [electron-builder.config.cjs](../electron-builder.config.cjs)
Problem: The Electron launch/build flow depended on hard-coded versioned filenames and config strings, so one missed version bump could launch or package the wrong HTML file.
Why It Matters: A routine version rename could silently produce a broken packaged build or a launcher that pointed at a missing entry file.
Acceptance Check: The packaged build and Electron boot path resolve their runtime entry through a single source of truth instead of duplicated versioned filename strings.
Notes: Resolved by introducing a shared runtime config module and moving builder config into code that reads the same entry-file source as Electron.

### QA-001: Heavy attack damage routing is incorrect
Severity: High
Status: Completed
Area: Battle Logic
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: Heavy attack routing did not match the intended split between `6` damage to all enemies on full success and `3` damage to a single random enemy on partial success.
Why It Matters: This broke one of the core offensive decision points in combat and made heavy attack stronger and less strategic than intended.
Acceptance Check: Heavy attack resolves exactly as designed, with `2/2` correct dealing `6` damage to all living enemies and `1/2` correct dealing `3` damage to one random living enemy.
Notes: Resolved by restoring heavy attack as a no-target AoE move and routing partial success to a random living target.

### QA-002: Prep music startup is still race-prone
Severity: High
Status: Completed
Area: Audio
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html), [electron/main.js](../electron/main.js)
Problem: Prep music had two startup paths and could double-start, reload, or hitch depending on timing between renderer setup, first interaction, and Electron window boot.
Why It Matters: Audio hitching on the first prep-screen interaction was visible to players and undermined startup polish.
Acceptance Check: Prep music starts once, does not restart on first interaction, and does not depend on competing initialization paths between the renderer and Electron shell.
Notes: Resolved by removing Electron-side injected startup calls and guarding renderer prep-music startup with a single in-flight promise.

### QA-003: Proxy Call cut-in timing is not awaited
Severity: Medium
Status: Completed
Area: UI
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: The Proxy Call cut-in was launched fire-and-forget instead of being awaited, so its overlay and voice timing could overlap banner flow or menu transitions.
Why It Matters: Presentation timing became inconsistent and made the power feel visually broken even when the underlying mechanic worked.
Acceptance Check: Proxy Call presentation completes in a deterministic order, with cut-in timing coordinated against the rest of the power activation flow.
Notes: Resolved by awaiting the cut-in before the active banner continues.

### QA-004: Standard attack victory path is not awaited
Severity: Medium
Status: Completed
Area: Battle Logic
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: The normal attack resolution path invoked `victory()` without awaiting it, unlike the Gambit KO flow.
Why It Matters: End-of-battle sequencing could diverge between otherwise similar win conditions, increasing the chance of overlapping UI or state transitions.
Acceptance Check: All win paths coordinate through the same awaited battle-end sequencing so victory presentation and cleanup run in a stable order.
Notes: Resolved by awaiting `victory()` in the standard attack path.

### QA-005: Heal banner can overstate actual HP restored
Severity: Medium
Status: Completed
Area: UI
Files: [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: The heal banner always displayed `HEAL +5 HP` even when actual recovered HP was lower because the player was near max health.
Why It Matters: The UI could misstate the result of an action and teach the player the wrong combat outcome.
Acceptance Check: Heal feedback always matches the real amount of HP restored after clamping to max HP.
Notes: Resolved by rendering the clamped heal amount in the banner text.

### QA-009: Renderer boot coupling for prep-audio startup is fragile
Severity: Medium
Status: Completed
Area: Electron Runtime
Files: [electron/main.js](../electron/main.js), [QBES_Battle_Prototype_v1.7.html](../QBES_Battle_Prototype_v1.7.html)
Problem: The Electron main process string-injected a call to a renderer-global prep-music function and swallowed failures, creating silent coupling between shell timing and renderer implementation details.
Why It Matters: Prep-audio regressions could reappear without obvious errors whenever renderer globals or initialization order changed.
Acceptance Check: Prep-audio startup uses an explicit, robust integration point between Electron and the renderer instead of string-injected global calls with silent failure handling.
Notes: Resolved by removing the injected renderer call and keeping prep-music ownership in the renderer runtime.
