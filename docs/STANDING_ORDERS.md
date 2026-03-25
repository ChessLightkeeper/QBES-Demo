# MASK QBES Standing Orders

## Product Rules
- Treat this repo as the MASK QBES main adventure module prototype for middle school and high school.
- Keep the project playable after each completed feature whenever possible.
- Break work into targeted, testable features.
- Avoid mixing risky refactors with unrelated feature work.
- Do not spend implementation time on visual novel scenes, main shell UI, videos, or other surrounding product layers unless they are required to support the QBES module directly.
- Use the existing elementary MASK product only as reference context, not as a rebuild target.

## Scope Rules
- Primary goal: produce a refined MVP / handoff prototype for downstream developers.
- Delivery target: Electron package.
- Favor clean module boundaries, data clarity, and handoff readability over premature production-scale systems.
- Assume successful concepts may scale quickly after handoff, so avoid MVP shortcuts that create obvious migration pain in data, state, content structure, or packaging.

## Scalability Rules
- Challenge feature ideas that add short-term complexity without clear MVP value.
- Push for data-driven structures when hardcoding would make later scaling expensive.
- Protect boundaries between the QBES module and the broader MASK shell so downstream integration stays clean.
- Identify which problems can be deferred safely and which must be solved correctly now because they affect scale, maintainability, or handoff quality.
- Call out when save/state, content versioning, encounter structure, or grade-band divergence will become expensive if ignored.

## Versioning Rules
- Use `develop` for active feature work.
- Treat `main` as the clean integration branch for verified development states.
- Treat `stable` as the promoted stable-release pointer only.
- Public handoff filenames should include a `v<major>.<minor>` tag for the primary HTML prototype file and packaged Windows executable.
- Keep `package.json` semver aligned with the public label, using patch `0` unless there is a reason to increment it.
- Commit at the end of each targeted feature.
- Create a checkpoint before risky refactors.
- Create another checkpoint after the risky refactor is working.
- Commit before and after dependency, packaging, or asset-structure changes.
- Create a stable cut after verified milestone or handoff-safe states.
- Stable cuts must come from committed Git history, not dirty working files.
- Do not start a new milestone with a dirty working tree.

## UI / UX Rules
- Default to a dark-mode presentation across the QBES module.
- Use neon glow / vaporwave accents, outlines, and borders instead of flat neutral framing.
- Reserve green and blue accent families for heroic / player-aligned elements.
- Reserve purple accent families for anti-hero or ambiguous-alignment elements.
- Reserve red, grey, or black accent families for enemy / hostile elements.

## Agent Notes
- Treat `docs/MASTER_OVERVIEW.md` as the project context anchor.
- Use `docs/Mask_Program_Overview.md` and `docs/Mask_Elementary_Summary.md` as high-level product reference.
- Update roadmap, decisions, and version log when plans or architecture change.
- Product-manager-style agents must actively advise and challenge the user on scope, scalability, and best practices instead of only organizing tasks.
- Subagents should surface technical and procedural risks proactively, including handoff problems, packaging issues, versioning gaps, data-structure weaknesses, and workflow concerns.
