# PinDou57

PinDou57 is a Codex skill that converts photographs of people and architecture into clean, buildable fuse-bead (perler-bead) grid patterns.

It supports two workflows:

- **Precision mode** (default): simplifies the source image, then renders an exact cell matrix with deterministic PNG and SVG output.
- **Prompt-only mode**: creates a faster approximate preview when exact cell counts are not required.

## Highlights

- Exact square-cell matrices for construction
- Person and architecture workflows
- Automatic 12/16/20/24-color palette caps
- Text-free PNG and SVG exports
- Optional JSON matrix export
- Cleanup rules that preserve meaningful facial and structural details

## Installation

Copy this repository into your Codex skills directory:

```text
~/.codex/skills/pindou57/
```

Restart Codex if the skill is not discovered automatically.

## Usage

Attach or provide a local photograph and ask Codex to use `$pindou57`, for example:

```text
Use $pindou57 to turn this portrait into an exact fuse-bead construction chart.
```

The skill recommends a grid size and asks for confirmation before generating the final construction chart.

## Deterministic renderer

The precision workflow uses the included PowerShell script:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/convert_to_bead_pattern.ps1 `
  -InputImage <simplified-image> -Columns <columns> -Rows <rows> `
  -SubjectType <person|building> -CleanupPasses <1|2> `
  -OutputBase <output-path-without-extension>
```

The renderer uses `System.Drawing` and is intended for Windows PowerShell environments.

## Repository structure

```text
SKILL.md
agents/openai.yaml
references/prompt-templates.md
references/quality-rules.md
scripts/convert_to_bead_pattern.ps1
```

## License

No open-source license has been selected yet. All rights are reserved unless a license is added by the repository owner.
