---
name: character-sprite-high-fidelity
description: Generate or plan high-fidelity character animation sprite sheets for QBES-style game assets. Use when Codex needs to create, adapt, or document non-pixel sprite-sheet workflows that match the fidelity, framing, and consistency of the approved high-fidelity reference sheets, including per-pose manifests, frame packing, and reference-driven animation generation.
---

# Character Sprite Sheet Generator

Generate high-fidelity 2D character animation sheets that match the visual fidelity and sheet structure used by the current approved reference assets.

Do not use pixel-art assumptions, chroma-key workflows, or tiny fixed sprite dimensions. Treat this as a modern raster character-animation pipeline.

## Output Standard

Match these qualities unless the user explicitly changes them:

- High-fidelity stylized game illustration, not pixel art
- Clean silhouette and readable body language
- Consistent costume, anatomy, proportions, lighting, and glow treatment across frames
- Single character only, unless the animation explicitly needs an effect or prop
- Uniform sheet layout with no visible borders, gutters, labels, or UI marks
- Background kept transparent when possible; otherwise use a flat dark fill that is easy to key or mask consistently

Anti-aliasing is allowed. The goal is clean rendered edges, not pixel-hard edges.

## Default Sheet Geometry

Use the current approved idle sheet as the default reference target.

### Baseline geometry

- Sheet size: `3072 x 3584`
- Grid: `4 columns x 8 rows`
- Cell size: `768 x 448`
- Used frames: `29`
- Fill order: left-to-right, top-to-bottom
- Unused cells: leave empty with the same background treatment as the rest of the sheet

Treat playback speed as metadata, not part of the image. Current runtime examples may use values like `15 fps` or `25 fps`, but the sheet itself should stay reusable.

## Composition Rules

Keep framing stable across the whole sequence:

- Preserve a consistent ground/baseline position for the feet
- Keep the body scale stable from frame to frame
- Avoid camera drift, lens drift, or perspective jumps
- Move the character through pose changes, not through random re-cropping
- Keep the character centered within the intended safe area of each cell

If an aura, weapon trail, or effect expands beyond the body silhouette, allow that effect to use more of the cell while keeping the character body itself consistent in perceived size.

## Workflow

### 1. Lock the reference look

Start from one approved character reference image or one approved sheet.

Preserve:

- face and hair shape
- skin tone and facial structure
- hairstyle, hair color, and hair length
- eye shape, eye color, and any glow treatment
- costume design
- costume colors, materials, paneling, seams, and silhouettes
- emblems, symbols, markings, and insignia placement
- gloves, boots, armor pieces, belts, and accessories
- body proportions
- pose attitude and character read
- lighting direction
- outline/glow treatment
- rendering style and fidelity
- all other visible character-specific details present in the reference images unless the user explicitly asks for a change

Treat the supplied reference image or reference sheet as the fidelity, framing, and character-detail anchor.

### 2. Define the animation manifest

Before generation, define:

- `animation_name`
- `frame_count`
- `fps`
- `sheet_width`
- `sheet_height`
- `columns`
- `rows`
- `cell_width`
- `cell_height`
- `fill_order`
- `background_mode`
- `baseline_rule`
- `effect_overflow_rule`

Do not bury these values in prose if the user will reuse the animation. Keep them explicit.

### 3. Generate frames with reference locking

Prefer generating either:

- individual frames
- or small frame batches

Then assemble the final sheet locally.

Do not rely on a model to improvise an entire large sheet perfectly in one pass unless the result has already proven reliable for that workflow.

For each frame, keep the prompt focused on:

- exact pose or motion beat
- same character as reference
- same camera angle
- same scale and framing
- same background treatment
- preserve every visible character detail from the reference images unless the prompt explicitly calls for a change

### 4. Assemble the sheet

Pack frames into the defined grid exactly.

Requirements:

- no visible separators
- no padding between cells
- no inconsistent cell sizes
- no accidental scaling differences between frames

If the last row is partial, keep the remaining cells empty but structurally intact.

### 5. Validate

Check:

- sheet dimensions
- grid math
- frame count
- alignment consistency
- silhouette stability
- clean edges
- animation readability at target FPS

Reject and regenerate if the character drifts, resizes, rotates unintentionally, or changes outfit/material rendering between frames.
Reject and regenerate if facial features, costume details, accessories, emblems, glow treatment, or other visible reference details are lost or altered without instruction.

## Prompt Guidance

Use prompt language that matches high-fidelity character art, for example:

- "high-fidelity stylized 2D game character"
- "clean transparent-background animation frame"
- "consistent character design locked to the reference"
- "same camera angle, same body scale, same lighting"
- "incremental motion step in an idle loop"
- "preserve all visible character details from the reference images"
- "do not change costume details, facial features, accessories, insignias, or effects unless explicitly instructed"

Avoid prompt language tied to pixel workflows, such as:

- "16-bit"
- "pixel art"
- "SNES/Genesis"
- "no anti-aliasing"
- "solid-color pixel edges"
- tiny fixed dimensions like `60px` or `75px`
- magenta chroma-key requirements unless the downstream tool absolutely requires it

## Validation Checklist

Reject outputs with any of these issues:

- frame-to-frame costume drift
- face drift or identity drift
- missing or altered accessories, insignias, or costume elements
- changed facial features, hair details, or glow details without instruction
- body scaling changes
- feet jumping vertically without intent
- different camera distance between frames
- broken hand anatomy
- glow/effect flicker that is unrelated to the action
- cropped limbs
- visible grid lines or sheet borders
- wrong cell count or wrong placement order

## Recommended Deliverables

When producing a reusable animation asset set, create:

- one approved character reference image
- one animation manifest per pose
- one final packed sheet
- optional exported individual frames for troubleshooting

If the sheet is for runtime use, also provide the metadata needed by the game:

- `frameCount`
- `fps`
- `columns`
- `rows`
- `cellWidth`
- `cellHeight`
- any pose-specific `scale`, `left`, or `bottom` offsets

## Anti-Patterns

Do not:

- force a pixel-art process onto high-fidelity rendered characters
- hardcode measurements from a different art pipeline
- use magenta-key cleanup as the default path when transparency is available
- accept a full sheet just because the total dimensions are correct
- let the model invent framing changes from frame to frame
- mix reference fidelity from one character with geometry from another without stating that explicitly
- drop or simplify visible character details that are present in the supplied references

Do:

- anchor to an approved reference
- keep geometry explicit
- separate generation from sheet packing when consistency matters
- treat style, geometry, and runtime metadata as distinct concerns
