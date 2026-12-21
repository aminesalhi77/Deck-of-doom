# Third-party notices — visual prototype

These are direct development-time dependencies only. No tool runtime or FFmpeg binary is a Godot dependency.

| Package | Version | License / use |
|---|---:|---|
| Motion Canvas (`@motion-canvas/core`, `@motion-canvas/2d`, `@motion-canvas/ui`, `@motion-canvas/vite-plugin`) | 3.17.2 | MIT; scene authoring and PNG sequence export. |
| HyperFrames | 0.10.58 | Apache-2.0; HTML composition and local MP4 rendering. |
| GSAP | 3.14.2 | NPM metadata says Standard “no charge” license; staged only in the ignored local promo-assets directory. The NPM tarball has no separate license-text file; `promo:prepare` creates `promo/assets/vendor/GSAP-LICENSE-NOTICE.txt` with the identifier and upstream terms link. Review those terms before redistribution or shipping. |
| `@sparticuz/chromium` | 158.0.1 | MIT package wrapper; includes a Chromium binary and its upstream third-party components/notices. Used locally only; do not treat the wrapper's license label as the complete license for every bundled component. |
| `puppeteer-core` | 26.0.0 | Apache-2.0; drives the local Chromium instance for Motion Canvas export. |
| Vite | 5.4.20 | MIT; local editor/build server. |
| TypeScript | 5.8.3 | Apache-2.0; build-time tool. |
| Pillow | 13.0.0 | MIT-CMU; packs the exported frames into a fixed-cell RGBA atlas. |
| `ffmpeg-static-electron-v5-linux-x64` | 5.2.5 | NPM metadata says MIT, but the bundled FFmpeg build enables GPL components (including `libx264`). Used as a local encoder only; review the binary's exact build configuration and obligations before distributing it. |
| `@ffprobe-installer/linux-x64` | 5.2.0 | GPL-3.0; local render/probe tool only. |
| DejaVu Sans / Serif | project copy | Font license is included from the repository in the generated local assets as `assets/fonts/LICENSE-DejaVu.txt`. |

The MP4 is an encoded review deliverable, not a bundle of the FFmpeg executable. Before redistributing a production video or shipping any media tool, review applicable source-offer, attribution, platform, and license obligations. The game does not link or distribute these packages. `Whisper` is not used: this prototype is silent and has no transcript to time.
