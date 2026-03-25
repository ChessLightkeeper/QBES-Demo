# MASK QBES Master Overview

## Project
- Working name: MASK QBES Prototype
- Product line: MASK middle school and high school experiences
- Deliverable: refined MVP / handoff prototype for the Question Based Encounter System
- Platform: Electron
- Module type: main adventure module battle mode only

## Product Context
- The existing elementary MASK product already exists as a separate Unity game.
- This repo is not rebuilding the elementary game.
- The elementary experience should be treated as narrative and pacing reference material only.
- The broader MASK program includes visual novel scenes, videos, main menu flows, and student-facing wrapper UI, but those are out of scope for this repo.

## In Scope
- Refine the Question Based Encounter System as a playable standalone module.
- Support middle school and high school versions of the MASK adventure experience.
- Build an MVP that demonstrates encounter flow, question flow, feedback, and core battle UX clearly enough for downstream developers to implement in the larger product.
- Deliver the prototype in an Electron package.

## Out of Scope
- Full visual novel implementation
- Main menu / shell UI outside the module
- Video systems
- Student resource center implementation
- Rebuilding the elementary Unity product
- Full production integration beyond what is needed to hand off the module cleanly

## Current State
- Current public prototype version: `v1.1`
- Primary prototype file: `QBES_Battle_Prototype_v1.1.html`
- Audio asset: `Cyber_Clash.mp3`
- Electron wrapper files live in `electron/` and `package.json`
- The project currently behaves as a standalone battle prototype and still needs refactoring into a cleaner handoff-ready MVP.
- Branch model:
  - `develop` for active work
  - `main` for verified integration states
  - `stable` for promoted stable cuts

## Current Goals
- Package the current prototype reliably in Electron.
- Refocus the prototype around the MASK QBES module instead of a generic battle prototype.
- Break the module into clear, handoff-ready features and supporting docs.
- Move toward a middle school / high school encounter MVP that can be given to implementation developers.
- Make architectural choices that support rapid scaling after MVP without overbuilding the prototype now.

## Constraints
- Keep the work centered on the QBES main adventure module only.
- Assume surrounding MASK content is handled elsewhere.
- Keep the prototype playable after each targeted feature whenever possible.
- Preserve a versioned trail through Git commits and checkpoints at risky points.
- Expect that successful prototype patterns may need to scale quickly into fuller implementations, so brittle one-off structures should be challenged early.

## Scalability and Handoff Notes
- MVP scope should stay narrow, but the module should be structured so downstream developers can extend content, encounter logic, and grade-band variants without rewriting the entire prototype.
- Areas that deserve early discipline: encounter data layout, question/content structure, save-state assumptions, packaging boundaries, and separation between module logic and surrounding product shell.
- Product guidance should challenge ideas that feel convenient now but would create obvious scaling or handoff problems later.

## Active Focus
- M1: Electron foundation and runnable standalone module
- M2: Refined QBES battle / question loop MVP
- M3: Data, tuning, and handoff readiness for middle school / high school implementation

## Primary References
- Program overview: `docs/Mask_Program_Overview.md`
- Elementary narrative summary: `docs/Mask_Elementary_Summary.md`
- Roadmap: `docs/ROADMAP.md`
- Standing orders: `docs/STANDING_ORDERS.md`
- Version log: `docs/VERSION_LOG.md`
- Decisions: `docs/DECISIONS.md`
- QA checklist: `docs/QA_CHECKLIST.md`
- Feature specs: `docs/FEATURES/`
