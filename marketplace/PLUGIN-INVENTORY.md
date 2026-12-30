# Marketplace Plugin Inventory (verbatim from catalog.json, schema 1)

Snapshot of the live catalog the Craft Anything APK reads (`Settings -> Plugins`).

**Source-verified fact:** the APK's `plugin_catalog.rs` line 72 skips any catalog entry whose id ends with `/craft-anything` — the "Craft Anything + Ghidra" plugin is therefore never shown, because its 335 tools ship inside the APK itself (`core/prebuilt/craft-anything-cli` + in-process engine). The remaining 16 entries appear in the order below.

| # | Plugin | id | version | sha256 (first 16) |
|---|---|---|---|---|
| 1 | AGY Video Studio 3D (Rust) | `agy-video-studio` | 3.0.2 | `3e059904711f3036…` |
| 2 | PeakCut Pro: Live & AI Clipper | `peakcut` | 1.0.0 | `011d9e25ea27bfb3…` |
| 3 | AGY Device Hub (Rescue Bridge) | `agy-device-hub` | 1.0.0 | `ecd410b0710e9675…` |
| 4 | Remotion Studio Android | `agy-remotion` | 1.0.1 | `2689fa14517ee441…` |
| 5 | Craft Anything + Ghidra | `craft-anything` | 0.5.0 | `492e168b15fa971a…` |
| 6 | CLI-Anything Studio & Hub | `cli-anything` | 1.0.0 | `fea75450003ebe89…` |
| 7 | ARTEX Audit Core & Dual-Graph | `artex-audit` | 1.0.0 | `cf60fe71259d2586…` |
| 8 | ARTEX API & Surface Recon | `artex-recon` | 1.0.0 | `55c61697e164603b…` |
| 9 | ARTEX Blue-Team Defense & Triage | `artex-defense` | 1.0.0 | `a36b34af4ed444e5…` |
| 10 | Unity Studio Android | `unity-android` | 1.0.0 | `e495ed60400fc278…` |
| 11 | Game Studio 2D/3D | `game-studio` | 2.0.0 | `8cf5607b6a5091cd…` |
| 12 | GitHub | `github` | 2.1.2-android | `5637cc5f6f353c9c…` |
| 13 | Chrome DevTools | `chrome-devtools-plugin` | 2.0.0-android | `055c7a64d5234d9d…` |
| 14 | Android CLI | `android-cli-plugin` | 1.0.16625374-android | `527eb08becc33108…` |
| 15 | Science | `science` | 1.3.2-android | `72377c4da2b6d795…` |
| 16 | AGY ADB Bridge | `agy-adb-bridge` | 1.0.1 | `70672586a7f8a107…` |
| 17 | AGY Office Studio (Rust ARM64) | `agy-office-studio` | 1.0.0 | `3e10823d609daebf…` |
