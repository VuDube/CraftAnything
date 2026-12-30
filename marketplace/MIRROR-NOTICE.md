# Mirror Notice — provenance & compliance

This directory mirrors the **metadata** of `Yhoanes/antigravity-android-plugins` (catalog.json + README.md) as of 2026-12-30, upstream commit tree `main`.

- **Why metadata only:** the upstream repository contains **no LICENSE file** (default: all rights reserved to Yhoanes). Bulk redistribution of its plugin binaries into a third-party public repo is therefore not authorized. The `catalog.json` hashes are the exact reconstruction recipe: every zip's SHA-256 is recorded and verified by CI (`.github/workflows/marketplace-integrity.yml`).
- **What the APK will read:** the app's catalog URL is a compiled constant (`plugin_catalog.rs` line 17) — plugins install **only** from `Yhoanes/antigravity-android-plugins`. This mirror is for provenance, integrity monitoring, and upstream-PR preparation, not for consumption by the APK.
- **Attribution:** all catalog content, plugin names, descriptions and binaries remain © Yhoanes. Personal/educational use only; no commercial redistribution.
