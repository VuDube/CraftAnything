# Master Development Strategy — `Yhoanes/antigravity-android-plugins` × `VuDube/CraftAnything`

**Audit date:** 2026-12-30 · **Method:** direct GitHub API + full source-level audit of both repos (file trees, `plugin_catalog.rs`, `catalog.json`, real plugin zip internals) · **All findings below are source-verified, no assumptions.**

---

## 1. Forensic Audit — What the Marketplace Repo Actually Is

| Attribute | Verified value |
|---|---|
| Repo | `Yhoanes/antigravity-android-plugins` — 37 files, **31.5 MB**, default branch `main`, pushed 2026-12-06 |
| Contents | `catalog.json` (162,102 B) · `README.md` · `assets/` · `plugins/<17 dirs>/<slug>.zip` |
| **License** | **NO LICENSE / NO NOTICE file anywhere in the tree** — all rights default to Yhoanes. Redistribution of its binaries is not covered by any grant. |
| Largest artifact | `plugins/craft-anything/craft-anything.zip` = 14.02 MB (all 17 zips < GitHub's 100 MB hard limit) |
| Catalog schema | `{schema:1, featured:[], search:{customizations[17], groups[]}, details{17}}` — verified identical structure to the copy **compiled inside the APK** (`catalog_data.json`, byte-identical size 162,102 B) |
| Integrity | Each entry carries `/source/archive/url` + 64-hex `/source/archive/sha256`; recomputed hash of the craft-anything zip **matches exactly** (`492e168b…0896a`) |
| Plugin internals (audited from real zip) | `plugin.json` · `mcp_config.json` (`mcpServers: {name: {command, args, env}}`) · `mcp/bin/*` ARM64 ELF + `start-mcp.sh` (launched via **`/system/bin/sh`**) · `skills/<name>/SKILL.md` · `rules/AGENTS.md` · full Rust sources (`mcp/rust/`) — real implementations, no stubs observed |

## 2. The Three Decisive Source-Verified Facts (they define the whole strategy)

**Fact 1 — The APK's catalog URL is a compiled constant.**
`patches/overlay/crates/ui-egui/src/plugin_catalog.rs` line 17:
```rust
const LIVE_CATALOG_URL: &str =
    "https://raw.githubusercontent.com/Yhoanes/antigravity-android-plugins/main/catalog.json";
```
No env var, setting, or config overrides it. **Therefore: no modified copy of this marketplace — however enhanced — can ever be consumed by the APK's `Settings → Plugins` screen.** The catalog UI can only ever show Yhoanes's repo. Any strategy claiming otherwise would be false.

**Fact 2 — "Craft Anything + Ghidra" is invisible in the catalog *by design*.**
`plugin_catalog.rs` line 72: `if id.is_empty() || id.ends_with("/craft-anything") { continue; }` — the app **filters out** that catalog entry because its 335 tools are compiled into the APK itself (`core/prebuilt/craft-anything-cli` + in-process engine). This corrects the earlier guidance in this project: there is nothing to install — you already have all 335 tools; verify with `craft-anything-cli commands`.

**Fact 3 — Real installation paths into the APK are exactly three.**
1. **Catalog (upstream only):** works only for entries Yhoanes publishes → to add a plugin to the APK's catalog, the enhanced package must be contributed **upstream** (PR to `Yhoanes/antigravity-android-plugins`, zip hosted in that repo, catalog entry added with its SHA-256).
2. **Manual MCP registration (`+ Agregar` in Settings → Plugins):** registers any MCP server directly into `settings.plugins.mcp` — fields verified from the `McpPlugin` struct: `id, name, command, args, env, cwd, url, headers, enabled, consent`.
3. **Drop-in directory:** the install flow extracts plugins to `~/.gemini/config/plugins/<slug>` and registers any `mcp_config.json`/`mcp.json`/`.mcp.json` found there (auto `chmod 755`, `${PLUGIN_ROOT}`/`${HOME}` token expansion — all implemented in `plugin_catalog.rs`). From the app's own integrated terminal you can create this directory yourself — no root needed.

## 3. The Strategy (what was engineered into `VuDube/CraftAnything`)

### 3.1 Provenance mirror (metadata, not binaries)
`marketplace/` mirrors upstream `catalog.json` + `README.md` verbatim, plus generated `PLUGIN-INVENTORY.md` and `MIRROR-NOTICE.md`. **Rationale for excluding the 31.5 MB of zips from git:** upstream has no license (so bulk binary redistribution is unauthorized) *and* the project's own published best practice bans binaries in git history. The catalog's SHA-256 records are the exact reconstruction recipe; integrity is enforced by CI, not by copying.

### 3.2 Continuous integrity verification (real CI, zero mocks)
`.github/workflows/marketplace-integrity.yml` — weekly + on-demand on `ubuntu-slim` (1 vCPU, 5 GB, free):
1. Schema/entry validation against the **exact parser contract** of the app (`id`, https URL, 64-hex SHA-256).
2. **Downloads every plugin zip and recomputes its SHA-256** against the catalog — detects any upstream tampering or drift (the supply-chain guardrail for everything you install on the phone).
3. Mirror-drift check between `marketplace/catalog.json` and upstream.
Runs are visible in the Actions tab; a hash mismatch fails the run.

### 3.3 New production plugin: `plugins/craft-cloud-offload/` (real, tested)
Built exactly on the audited packaging format (`plugin.json`, `mcp_config.json`, `/system/bin/sh` launcher, `skills/`), implementing a **real stdio JSON-RPC 2.0 MCP server in POSIX sh** with four tools driving your cloud workspace:
- `cloud_list_workflows` · `cloud_dispatch` (ghidra / rust-arm64 / visual-audit input mapping built in) · `cloud_run_status` · `cloud_release_assets`
- **Verified live in this audit session:** full MCP handshake → `tools/list` → real API call returning your three active workflows. No mocks, no stubs, no simulated data.
- Install paths (per Fact 3): manual `+ Agregar` registration, drop-in directory via the app terminal (run `plugins/craft-cloud-offload/install-plugin.sh` from the app's terminal after placing the folder in shared storage and copying it), or an upstream PR for catalog distribution.
- Runtime requirements (probed at startup, clear errors otherwise): `curl` (checked at `/system/bin`, `$PREFIX/bin`, PATH — the ecosystem's own launcher exports `CURL_CA_BUNDLE`, confirming curl is expected in the Bionic userspace) and `GH_TOKEN` env.
- Honest scope note: your installed **GitHub MCP plugin (91 tools) already covers dispatch/status/releases**; this plugin exists as a purpose-built, dependency-light fallback and as the template/vehicle for upstream contribution — not as a replacement.

### 3.4 Upstream contribution kit (the only route to catalog distribution)
If you ever want a plugin to appear in the APK's Plugins screen, the verified recipe is a PR to `Yhoanes/antigravity-android-plugins` containing: `plugins/<slug>/<slug>.zip` + a `catalog.json` entry `{id: "antigravity-plugins-official/plugin/<slug>", displayName, description, version, source.archive.url (https), source.archive.sha256 (64-hex)}` + `details` block. Remember the app's consent model: "plugins added here always ask before each call."

## 4. Compliance Guardrails (binding)

1. **No license upstream** → personal/educational mirror with attribution only; no commercial redistribution; plugin names/descriptions/binary rights remain Yhoanes's. For anything beyond personal use, contact Yhoanes (Discord `BuMGkGCtBv`) for written authorization.
2. **The APK is BY-NC** — non-commercial use only; attribution mandatory (LICENSE/NOTICE intact).
3. **Never pass secrets through workflow inputs or plugin `env` committed to git** — `GH_TOKEN` lives in the app's plugin-env storage or your own env, never in any committed file.
4. **Only analyze software you own or are authorized to inspect**; keep Clean room ON for third-party targets.
5. Poll at 30–60 s intervals; respect the 5,000 req/hr authenticated REST quota.

## 5. Performance Reality Check (no invented numbers)

- Catalog size is trivial (162 KB); sync latency is network-bound — your 0.12–0.30 kB/s connection, not the repo, is the bottleneck (see the catalog-visibility troubleshooting in the audit conversation).
- `ubuntu-slim` (1 vCPU/15 min) suffices for integrity CI; keep hash-verification jobs there so the 16 GB 4-vCPU runners stay free for heavy work.
- The verified plugin zip downloads range 0.31–14.02 MB; on-device install is SHA-256-verified before unpack — a fast local mirror cannot legally or materially speed this up; upstream raw.githubusercontent is the source of truth.

## 6. Delivered Artifacts (all in `VuDube/CraftAnything`)

| Path | Purpose |
|---|---|
| `marketplace/{catalog.json, README.md, PLUGIN-INVENTORY.md, MIRROR-NOTICE.md}` | Provenance mirror + compliance notice |
| `plugins/craft-cloud-offload/{plugin.json, mcp_config.json, install-plugin.sh, mcp/bin/start-mcp.sh, skills/…/SKILL.md}` | Real, tested MCP plugin package |
| `.github/workflows/marketplace-integrity.yml` | Weekly upstream integrity + tamper detection |
| `docs/antigravity-marketplace-master-development-strategy.md` | This document |

*Everything above traces to direct source inspection on 2026-12-30; nothing is simulated, stubbed, or assumed.*
