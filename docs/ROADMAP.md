# MASK QBES Roadmap

## Product Framing
- This roadmap is for the MASK middle school and high school QBES module only.
- The elementary Unity game is a reference product, not a build target for this repo.
- Surrounding VN scenes, videos, and shell UI are external dependencies and should be assumed to exist outside this prototype.

## Milestones
- M1: Electron app boots, runs locally, and packages as a standalone module.
- M2: QBES encounter loop is stable and demonstrates the intended main adventure module flow.
- M3: Question content, enemy/encounter data, and tuning are externalized enough for clean handoff.
- M4: Middle school / high school adaptation points are documented and represented in the prototype structure.
- M5: Handoff-ready MVP package with docs, QA checklist, and version trail.

## Current Milestone
- M1: Electron foundation and module framing

## Next Features
- Verify Electron boot and packaging.
- Refine the encounter loop around MASK QBES expectations.
- Extract configurable encounter/question content from the single-file prototype.
- Add handoff documentation for developers implementing the broader product.

## Asset Pipeline (planned, in progress)
- S3 bucket: `electron-asset-package` (us-east-1), managed by backend dev.
- All sprite sheets and image assets will be uploaded to S3 with clean filenames (no spaces or special characters).
- Backend provides a single endpoint (`GET /assets/signed-urls`) that returns a JSON manifest of asset keys to 7-day pre-signed S3 URLs.
- On launch, the Electron app fetches the manifest and runs a preloader that downloads and caches all assets before showing the battle screen.
- Once cached, the session has zero network dependency for assets.
- The HTML runtime replaces all hardcoded `assets/` paths with URLs from the manifest.
- This work is blocked on: (1) backend endpoint being live, (2) renamed assets uploaded to bucket, (3) endpoint URL confirmed.
- Preloader UI (loading screen with progress) will be built alongside the manifest fetch integration.
