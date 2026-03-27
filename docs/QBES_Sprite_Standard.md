# QBES Sprite Standard

## Purpose

This is the default geometry and QA standard for high-fidelity QBES character animation sheets.

## Default Geometry

- Sheet size: `3072 x 3584`
- Grid: `4 columns x 8 rows`
- Cell size: `768 x 448`
- Used frames: `29`
- Fill order: left to right, top to bottom
- Unused cells stay empty but keep the grid intact

## Runtime Metadata

Keep these values explicit with every animation:

- `frameCount`
- `fps`
- `columns`
- `rows`
- `cellWidth`
- `cellHeight`
- pose-specific `scale`
- pose-specific `left`
- pose-specific `bottom`

## Character Consistency Rules

Preserve all visible reference details unless the user explicitly requests a change:

- facial structure
- skin tone
- hair shape, color, and length
- eyes and glow treatment
- costume colors and materials
- armor pieces and accessories
- insignias, symbols, and markings
- body proportions
- lighting direction
- rendering fidelity

## Framing Rules

- Stable camera angle
- Stable body scale
- Stable foot baseline
- No random re-cropping
- Effects may extend farther than the body, but the body size should remain consistent

## QA Fail Conditions

Reject and revise if any of these appear:

- character drift
- costume drift
- missing or altered accessories
- face drift
- scale drift
- baseline drift
- broken hands or anatomy
- cropped limbs
- wrong frame count
- wrong grid placement
- visible separators or gaps between cells
