# Quality and sizing rules

## Contents

1. Dimension recommendation
2. Generic color policy
3. Acceptance checks
4. Retry priorities

## Dimension recommendation

Preserve the source aspect ratio. Calculate the shorter side from the chosen longer side and round to the nearest whole cell. Never stretch the subject to match a preset grid.

Use these starting points, then increase size when key recognition features would collapse:

| Source | Recommended long side |
| --- | ---: |
| Head-and-shoulders portrait with simple features | 48–64 cells |
| Detailed portrait, accessories, or expressive hands | 64–80 cells |
| Half-body or full-body person | 72–96 cells |
| Simple building facade or isolated landmark | 72–96 cells |
| Building with important windows, rooflines, and surroundings | 96–120 cells |
| Dense architectural scene | 120–160 cells |

Keep the shorter side at least 32 cells unless the source is unusually narrow. There is no fixed upper limit, but explain that total bead count equals `columns × rows`. Choose the smallest grid that preserves identity or architectural recognition.

## Generic color policy

The renderer owns the fixed 24-color generic palette. It automatically chooses a maximum palette size according to grid area, color variance, and edge complexity:

- 12 colors for simple, small, low-variance sources.
- 16 colors for ordinary portraits and simple architecture.
- 20 colors for detailed portraits and varied architecture.
- 24 colors for complex buildings or highly varied scenes.

The result may use fewer colors when the source does not need the full cap. These are generic visual colors, not guaranteed product-brand codes.

For architecture, start with two cleanup passes. Use one pass for a person so that small facial features are less likely to be merged. Do not automatically increase every building to 24 colors; reserve 24 for sources whose measured edge and color complexity require it.

## Acceptance checks

Accept the result only when all checks pass:

- The subject framing matches the source and nothing important is cropped by processing.
- The semantic source aspect ratio matches the confirmed grid ratio without stretching or subject-cropping.
- A person has a uniform white-bead background; a building retains only broad, simplified environmental regions.
- The grid is exactly `columns × rows`, with square cells and complete rectangular coverage.
- The SVG `viewBox` equals the matrix dimensions multiplied by the cell size.
- Every bead fill is one exact palette color; grid lines are separate light-gray vector strokes.
- The used fill-color count does not exceed the selected palette cap.
- There are no gradients, transparency, texture, simulated round beads, letters, numbers, coordinates, legends, watermarks, or logos in the chart.
- Low-contrast isolated noise is removed. Necessary high-contrast eyes, nostrils, mouth corners, buttons, windows, doors, and roof details may remain one cell wide.
- PNG and SVG show the same matrix.

## Retry priorities

When a result fails, correct issues in this order:

1. Subject identity, building silhouette, photographed framing, and original perspective.
2. Grid dimensions and complete coverage.
3. Major color regions and background policy.
4. Removal of noise and unnecessary single cells.
5. Minor palette or grid-line styling.

Do not solve a recognition failure by adding random micro-detail. Increase the grid dimensions or improve the semantic simplification instead.
