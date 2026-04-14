# QBES Decisions

## Format
- Date:
- Decision:
- Reason:
- Impact:

## Entries
- Date: 2026-03-25
- Decision: This repo will focus on the MASK Question Based Encounter System as the main adventure module only.
- Reason: The surrounding product layers such as VN scenes, shell UI, and videos are being handled outside this project.
- Impact: Work should prioritize the battle / question module MVP and avoid scope creep into the rest of the program shell.

- Date: 2026-03-25
- Decision: The primary target is the middle school and high school versions of MASK.
- Reason: The elementary MASK product already exists as a separate standalone Unity game.
- Impact: Elementary content should be used as reference context, while this prototype should support a newer module handoff for later grade bands.

- Date: 2026-03-25
- Decision: The prototype deliverable will be packaged in Electron.
- Reason: The current handoff target is a desktop-packaged MVP rather than a Unity rebuild or direct production integration.
- Impact: Packaging, local assets, module startup, and handoff documentation must all be compatible with an Electron delivery model.

- Date: 2026-03-25
- Decision: Product management on this repo should actively challenge scope and architecture with rapid scaling in mind.
- Reason: This prototype is expected to evolve quickly after handoff, so passive planning would allow brittle MVP shortcuts to harden into expensive rework.
- Impact: Planning and feature reviews should evaluate scalability, module boundaries, data structure, save-state assumptions, and handoff quality alongside immediate MVP value.

- Date: 2026-03-25
- Decision: Product planning for this repo should actively optimize for post-MVP scaling and clean developer handoff.
- Reason: The expected path after prototype validation is rapid scaling into a broader implementation.
- Impact: PM/advisor guidance should challenge brittle shortcuts and emphasize data shape, module boundaries, versioning discipline, and maintainable extension points.

- Date: 2026-04-14
- Decision: All sprite sheets and image assets will be hosted in an AWS S3 bucket and loaded at runtime via backend-generated signed URLs rather than embedded as base64 or bundled local files.
- Reason: Base64-embedded assets bloat the monolithic HTML file significantly, increasing parse cost and making the file harder to maintain. Bundled local assets create packaging overhead and complicate future content updates. S3-hosted assets with signed URLs keep the runtime file lean and decouple content from code.
- Impact: The Electron app will fetch a signed URL manifest from a backend endpoint on launch (`GET /assets/signed-urls`). The backend generates fresh signed URLs with a 7-day TTL (`ExpiresIn: 604800`) using IAM user credentials against the `electron-asset-package` bucket in `us-east-1`. The renderer uses a preloader to download and cache all assets before the battle screen is shown, so in-game there is no network dependency. Assets must be renamed to remove spaces and special characters before upload. The HTML runtime replaces all hardcoded `assets/` paths with URLs from the manifest. Sprite sheets remain PNG format — streaming is not applicable to static image files and the preload-then-cache model achieves the same UX result.
