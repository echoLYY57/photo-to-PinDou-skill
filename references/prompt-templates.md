# Image-generation prompt templates

## Contents

1. Precision source: person
2. Precision source: building
3. Prompt-only approximation: person
4. Prompt-only approximation: building
5. Compact negative guidance

Replace bracketed variables before use. When editing a supplied photo, include that photo as the image reference.

## Precision source: person

> Transform the referenced photograph into a clean, flat-color source image for later deterministic fuse-bead pattern conversion. Preserve the person's identity, facial expression, pose, proportions, clothing, important accessories, original camera view, and exact photographed crop. Do not invent or complete any body part outside the frame. Remove the entire background and replace it with uniform pure white. Simplify hair, skin, clothing, and shadows into broad connected color regions using approximately [12–20] visually distinct flat colors. Keep only recognition-critical facial features and clothing details. Prefer color-region separation; avoid a heavy dark outline. Use hard edges, no gradients, no texture, no soft shadows, no noise, no text, no grid, no pixel-cell overlay, and no simulated beads. Output a centered, complete flat graphic with the same aspect ratio as the source.

## Precision source: building

> Transform the referenced architectural photograph into a clean, flat-color source image for later deterministic fuse-bead pattern conversion. Preserve the building's silhouette, roofline, window and doorway rhythm, major structural divisions, original camera perspective, framing, and recognizable colors. Do not rectify the facade or invent missing architecture. Retain only useful scene context such as sky, ground, major vegetation, and adjacent structures, simplified into broad connected flat-color regions. Remove signage text, tiny masonry, reflections, foliage noise, wires, people, vehicles, and incidental clutter unless essential to recognition. Use approximately [16–24] visually distinct flat colors, with hard edges and minimal dark outlining. No gradients, texture, soft shadows, noise, text, grid, pixel-cell overlay, or simulated beads. Output the same aspect ratio as the source.

## Prompt-only approximation: person

> Create an approximate fuse-bead construction chart from the referenced person photograph, visually targeting [COLUMNS] × [ROWS] square cells. Preserve identity, expression, pose, proportions, clothing, original view, and photographed crop; never invent off-frame anatomy. Remove the background and fill it with white bead cells. Render one flat solid color per complete square cell, using 12–20 colors, connected regions, minimal outline, crisp stair-step edges, and a uniform light-gray square grid aligned over the entire rectangular board. No text, coordinates, legend, numbers, gradients, texture, round beads, half-cells, perspective grid, or decorative elements. Keep the whole subject inside the board.

## Prompt-only approximation: building

> Create an approximate fuse-bead construction chart from the referenced architectural photograph, visually targeting [COLUMNS] × [ROWS] square cells. Preserve the original perspective, framing, silhouette, roofline, window rhythm, major structures, and recognizable colors. Simplify sky, ground, vegetation, and nearby context into broad flat regions. Render one flat solid color per complete square cell, using 16–24 colors, crisp stair-step edges, minimal outline, and a uniform light-gray square grid aligned over the entire rectangular board. Remove tiny texture, signage text, clutter, gradients, reflections, noise, round beads, half-cells, coordinates, legends, numbers, and watermarks.

## Compact negative guidance

Use only when the image tool supports a separate negative prompt:

> photo mosaic, ordinary pixel illustration without a grid, realistic plastic beads, round beads, 3D board, perspective grid, distorted cells, broken grid, half-cells, anti-aliased color boundaries, gradients, texture, noise, random single pixels, text, numbers, coordinates, legend, logo, watermark, cropped subject, invented anatomy, invented architecture

