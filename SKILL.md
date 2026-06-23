---
name: pindou57
description: Convert uploaded or local photographs of people and architecture into clean, buildable fuse-bead/perler-bead grid patterns. Use when Codex needs to turn a real photo into an exact square-cell construction chart, recommend and confirm grid dimensions, simplify a person onto a white-bead background, preserve a simplified architectural scene, render text-free PNG and SVG charts, or offer a faster prompt-only approximation.
---

# Photo to Bead Pattern

Create a real cell matrix first and render the chart from that matrix. Do not treat an image that merely resembles a grid as an exact construction chart.

## Choose the mode

- Use **precision mode** by default. Generate a simplified flat-color source, then run `scripts/convert_to_bead_pattern.ps1` to enforce the grid, palette, and exports.
- Use **prompt-only mode** only when the user explicitly requests speed, a concept preview, or no deterministic post-processing. State that its grid is approximate and do not promise exact cell counts or SVG output.
- Read `references/prompt-templates.md` before generating or simplifying an image.
- Read `references/quality-rules.md` when selecting dimensions or validating a result.

## Precision workflow

1. Inspect the complete source photograph. Classify it as `person` or `building`; ask only if the intended subject is genuinely ambiguous.
2. Preserve the photograph's framing and view. Never invent body parts outside the photographed frame. Keep a building's original perspective rather than rectifying it.
3. Recommend an integer grid size that follows the source aspect ratio and the complexity guidance in `references/quality-rules.md`. Arbitrary dimensions are allowed; do not force multiples of 29.
4. Ask for one preflight confirmation containing only the recommended `columns × rows`, precision mode, and total bead count `columns × rows`. Do not show an intermediate image.
5. Produce a semantic simplification source from the photo using the relevant precision prompt in `references/prompt-templates.md`:
   - For a person, remove the background and replace every outside-subject area with uniform white.
   - For a building, retain the original view and simplify important sky, ground, vegetation, and adjacent structural context into broad flat regions.
   - Do not add a grid at this stage. Avoid tiny texture, text, gradients, simulated beads, and decorative inventions.
6. Inspect the simplification internally. Retry up to two times if identity, expression, photographed crop, building silhouette, perspective, or major color regions were materially changed. Do not ask the user to approve the intermediate result.
7. Normalize the simplification source to the confirmed grid aspect ratio before rendering. Crop only expendable sky or ground; never crop the person, building, roof ornament, eaves, railings, or stairs. Do not stretch the source. This prevents letterbox bead columns when an image tool returns a standard aspect ratio.
8. Run the deterministic renderer. Use two cleanup passes for architecture and one for people:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/convert_to_bead_pattern.ps1 `
     -InputImage <simplified-image> -Columns <columns> -Rows <rows> `
     -SubjectType <person|building> -CleanupPasses <1|2> `
     -OutputBase <output-path-without-extension>
   ```

9. Deliver both the text-free PNG and SVG. Do not expose the semantic simplification image unless the user requests it.
10. Validate the outputs using `references/quality-rules.md`. Fix and rerun instead of presenting a failed chart.

## Rendering rules

- Treat every matrix cell as exactly one bead and one flat palette color.
- Fill the entire rectangular board. White background cells are white beads and count toward the total.
- Use the built-in generic palette with an automatically selected cap of 12, 16, 20, or 24 colors.
- Prefer color-region separation over dark outlines. Preserve only necessary high-contrast facial, window, doorway, or structural details.
- Use uniform light-gray grid lines. Do not add heavier interval lines, coordinates, labels, legends, color codes, logos, or statistics to the chart.
- Keep square cells, crisp edges, no perspective grid, no half-cells, and no anti-aliased fill boundaries.
- Use balanced cleanup: merge low-contrast isolated noise while retaining meaningful high-contrast one-cell details.

## Prompt-only workflow

Use the matching prompt-only template in `references/prompt-templates.md`. Include the recommended dimensions as a visual target, not a guarantee. Return a PNG image and explicitly call it an approximate pattern. If the user requests an exact SVG, switch to precision mode and run the renderer.

## Failure handling

- If the source image is missing, request it.
- If the subject is cropped in the photo, preserve that crop; never complete unseen anatomy or architecture.
- If text or signage is important to a building, represent only its large shape and color unless the user explicitly requests readable lettering. Precision lettering requires a separate user-approved matrix design step.
- If the deterministic script cannot run, do not relabel prompt-only output as exact. Report the limitation and provide the approximate mode only with the user's consent.
