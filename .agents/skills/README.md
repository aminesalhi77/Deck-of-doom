# Local art-production skills

These agent reference skills are vendored from [`EL4CTEO/blender-skills`](https://github.com/EL4CTEO/blender-skills), pinned to commit `164b01d081a3a45920402b527c0dddb4b02a3b14` (MIT; license included as `EL4CTEO-BLENDER-SKILLS-LICENSE`). Only the following task-relevant skills are included:

- `blender-core` — scene inspection and repeatable Blender execution.
- `blender-game-optimization` — mesh/texture budgets and LOD planning.
- `blender-pbr-materials` — materials, surface detail and decals.
- `blender-environment-kits` — modular environments and procedural terrain.
- `blender-export-pipelines` — GLB export and Godot-oriented round-trip checks.
- `blender-asset-qa` — geometry, UV, material and visual review.

## Use in Deck of Doom

These are development-time instructions and helpers, not runtime game dependencies. Consult `blender-core` first, then only the specialist needed for a requested 3D asset. Preserve the original art direction in `ART_DIRECTION.md`; use project-owned source files and verify exports in the Godot project before treating them as approved. Keep source `.blend` files and generated renders in the existing asset-production conventions, not in the runtime scripts.

This checkout currently has no Blender executable or connected Blender MCP session, so the bundled Blender scripts have **not** been run and no output from them is claimed as verified. The system has no global FFmpeg or Whisper executable; `tools/visual-prototype/` uses project-local npm FFmpeg/Chromium binaries for its promo prototype only. Whisper remains uninstalled and unused because the prototype has no speech. Executing the Blender workflows still requires installing/configuring Blender in the production environment.
