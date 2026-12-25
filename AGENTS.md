# Agent notes for Deck of Doom

- Keep game rules, saves, and campaign transactions authoritative; art and motion tooling must remain presentation-only.
- For a requested 3D/game-asset task, start with `.agents/skills/README.md`, then consult the selected local Blender skill(s). Follow the existing `ART_DIRECTION.md` and verify exported assets in Godot where possible.
- The Blender skill scripts are development tooling. Do not run them until Blender is available; keep `.blend` sources and intermediate renders out of gameplay code.
- Motion Canvas/HyperFrames-style work is for rendered trailers, explainers, or pre-rendered cinematics; use Godot-native PNG/GLB resources for interactive runtime visuals. The current small workflow lives in `tools/visual-prototype/`; read its README before changing it. FFmpeg is a media conversion/render assembly tool, and Whisper is for speech transcription/caption timing—not illustration.
- Keep the generated Godot atlas distinct from the rendered promo MP4. The MP4, image sequence, promo staging copies, browser, and FFmpeg tooling are local development outputs; do not wire them into runtime or commit the render caches.
- Do not add a large media framework or generated video to the runtime project without a concrete asset brief and a review of output size, license, and platform support.

## ECC reference use

- For every task in this repository—small or large, coding, documentation, planning, review, or verification—start by searching the vendored `tools/ecc/skills/`, `tools/ecc/commands/`, and `tools/ecc/workflows/` for relevant guidance. Use relevant ECC guidance throughout planning, execution, and verification as applicable, and revisit it if the task scope changes. Do not limit ECC consultation to small tasks.
- Read only the relevant ECC material, not the entire catalog. If nothing applies, note that and proceed without forcing unrelated guidance.
- ECC is an optional development-time reference, not a Godot runtime dependency and not an Arena plugin. Its files do not change Arena's built-in behavior.
- Treat vendored ECC content as third-party reference material. Existing project rules, user intent, and higher-priority instructions take precedence. Do not run ECC installers, hooks, or scripts automatically; review a specific tool and its dependencies before any requested execution.
