# Craft Anything Android — Ultimate Master Forensic Report, Noob Manual & Zero-Cost GitHub Offload Blueprint

**Audit date:** December 30, 2026 · **Subject:** `Yhoanes/craft-anything-android` and its APK (`com.ca.ide` v0.7.0-r7) · **Target device:** Xiaomi Redmi 15C 4G (4 GB RAM, eMMC 5.1)

**Verdict:** `Yhoanes/craft-anything-android` is a real, directly inspectable, non-official Android ARM64 port of the upstream open-source engine `storytold/craft-anything` v0.7.0. On a 4 GB RAM Redmi 15C it runs its core studio and lightweight Rust tools (the device meets the app's *minimum* spec of 4 GB), but every heavy workflow the app itself flags for 8–16 GB RAM — on-device Ghidra 12.1.4 decompilation, Rust/Clang compilation, Godot 4 builds, headless Chromium, Blender/Remotion video pipelines — must be offloaded to GitHub's free public-repo runners (4 vCPU / 16 GB RAM, $0) using the blueprint in Part 7.

Unlike earlier draft reports in this project that claimed "direct inspection was blocked," this audit **read the repository, its license, its NOTICE, its release metadata, the plugin marketplace, and the upstream engine directly through the GitHub API**. Every load-bearing claim below carries a verification marker.

---

## 0. Evidence Ledger — How Each Fact Was Verified

| Method | What it verified | Date |
|---|---|---|
| GitHub REST API — repo metadata, file trees, file contents | Repo existence, stars, topics, structure, README.md, LICENSE, NOTICE, `core/` prebuilt layout, marketplace `plugins/` tree (17 plugins), marketplace `craft-anything` plugin artifact (14,705,008 B) | 2026-12-30 |
| GitHub Releases API | v0.7.0-r7 and v0.7.0-r6 release notes, APK sizes, SHA-256 checksums, signing certificate SHA-256, package ID, versionCode | 2026-12-30 |
| GitHub REST API — upstream | `storytold/craft-anything` tree, full README.md (320 tools, workflow, modes, license), v0.7.0 nightly releases through 2026-12-29 | 2026-12-30 |
| Official GitHub docs (WebFetch) | Hosted runner specs, free/unlimited standard runners on public repos, 2 GiB release-asset limit, 1,000 assets/release, Pages limits (1 GB / 100 GB-mo), Codespaces free quota (120 core-hrs / 15 GB-mo), Actions artifact storage (500 MB pool, GB-hour accrual), 10 GB cache/repo | 2026-12-30 |
| Web search, 4 independent sources | Redmi 15C 4G hardware: Helio G81 Ultra (MT6769), 2×2.0 GHz A75 + 6×1.7 GHz A55, Mali-G52 MC2, LPDDR4X + eMMC 5.1, 4/6/8 GB SKUs, Android 15 | 2026-12-30 |

**What was NOT verified and must not be treated as fact:** the "55k+ stars" upstream figures quoted in earlier draft reports from third-party aggregator sites (unconfirmed — treat upstream popularity as unverified); any internal Java source-line-level claims (source was inspected at tree level, not exhaustively); the GitHub Pages homepage badge (`yhoanes.github.io/craft-anything-android/` is linked in the README, but the repo's `has_pages` flag was `false` at audit time — the site may be hosted elsewhere or not yet published).

### Corrections Ledger vs. Earlier Drafts in This Project

| Earlier claim | Verified reality (2026-12-30) |
|---|---|
| "Direct repo inspection blocked; only topic-index metadata" | **Wrong.** Full API inspection succeeded — repo, README, LICENSE, NOTICE, releases, marketplace all read directly. |
| "4 stars when indexed" | **6 stars** now (plus 4 forks, 6 watchers). |
| Plugin path `antigravity-plugins-official/plugin/craft-anything` | **Wrong.** Actual layout is `plugins/<name>/` (17 dirs); craft plugin artifact is `plugins/craft-anything/craft-anything.zip` (14.7 MB). |
| GitHub MCP plugin "v2.1.1-android" | App README lists **v2.1.1** (91 tools). `-android` suffix unconfirmed for this repo. |
| App has no zero-login AI option; BYOK/CLI agents required | **New fact (r6/r7):** zero-login **Free Models** (`kilo-auto/free`, `FreeGatewayModel`, 8 verified 0-cost tool-calling models, up to 1M context) works on first launch with no account or key. |
| Ghidra setup is only via `craft-ghidra-setup` (~450 MB) | For this app: **Settings → Engines → Get Ghidra** 1-tap installer (OpenJDK 21 ARM64 + Ghidra 12.1.4, automatic device-RAM heap sizing). |
| Unverified APK checksums | **Published & recorded:** see Part 1.2. |

---

## 1. Forensic Audit & Provenance

### 1.1 Identity Matrix (all values read from the live repository)

| Attribute | Verified value |
|---|---|
| Repository | https://github.com/Yhoanes/craft-anything-android |
| Owner / Author | Yhoanes (user ID 142276315) |
| Created / last push | 2026-12-21T20:09:42Z / 2026-12-22T01:13:29Z |
| Default branch | `main` |
| Language | Java (Android host), with prebuilt Rust core (`core/prebuilt/arm64-v8a/`) |
| Stars / forks / watchers | 6 / 4 / 6 (early-stage; not an official release) |
| Size | 111,480 KB (≈111 MB — includes prebuilt binaries) |
| Topics | ai-agent, android, arm64, bionic, craft-anything, ghidra, mcp, reverse-engineering, rust |
| SPDX license | `NOASSERTION` ("Other") — custom **Non-Commercial & Mandatory Attribution (BY-NC)** license, Apache-2.0 as Part II base; **Part I (NC + attribution) prevails on conflict** |
| Open issues | 1 (untriaged at audit time) |
| Homepage badge | https://yhoanes.github.io/craft-anything-android/ (`has_pages=false` in API — unconfirmed) |
| Community | Discord invite `discord.gg/BuMGkGCtBv` (from README badge) |
| Upstream engine | `storytold/craft-anything` v0.7.0 — **MIT OR Apache-2.0**, "ArtCraft Team", early alpha, active v0.7.0 nightly releases through 2026-12-29 |

**Provenance chain:** Yhoanes's NOTICE declares the app bundles upstream Craft Anything v0.7.0 (MIT OR Apache-2.0), NSA Ghidra 12.1.4 decompiler & Sleigh (Apache-2.0), Meta Zstandard (BSD), Termux Bionic bootstrap & ripgrep (GPLv3/MIT/Unlicense), Shizuku rish (Apache-2.0), and Noto Sans Arabic (SIL OFL 1.1). The port itself is **BY-NC**: personal, educational, research, non-commercial use only; selling, paywalling, commercial bundling, or rebranding requires prior written authorization from Yhoanes; attribution must be preserved.

**Is it official?** No. Upstream ArtCraft distributes official desktop builds (Windows/macOS/Linux/FreeBSD + a WASM browser viewer) and does not publish an official native Android APK. This is an independent community port with its own signing identity — audit it before trusting it with anything sensitive.

### 1.2 Release & Artifact Verification (the numbers you must check before installing)

| Field | v0.7.0-r7 (latest) | v0.7.0-r6 |
|---|---|---|
| Published | 2026-12-22T01:13:30Z | 2026-12-21T20:11:33Z |
| APK | `CraftAnything-v0.7.0-r7.apk` | `CraftAnything-v0.7.0-r6.apk` |
| Size | 89,381,762 B (85.24 MiB) | 84.23 MiB |
| Package / versionCode | `com.ca.ide` / 70008, API 28+ (Android 9+) | `com.ca.ide` / 70007 |
| **APK SHA-256** | `c1d7df5b5548454bbfe808672c12a2ab4879f0b4038d9c1cef0bf117373d07f3` | `77124b1567132698181ea8c777f512f27389a51a9a114d1b576694f0f52b6df3` |
| **Signing cert SHA-256** | `ab3d4877125bacdf5f1f8457b5d42b5705222baf9ef452039414e38e5f7c9b44` | identical (same RSA-4096 release keystore → in-place OTA safe) |

**Install-time verification procedure (do this on the phone or any PC):**
1. Download **only** from https://github.com/Yhoanes/craft-anything-android/releases/latest — never from third-party APK mirrors.
2. Verify the SHA-256. On a PC: `certutil -hashfile CraftAnything-v0.7.0-r7.apk SHA256` (Windows) or `sha256sum CraftAnything-v0.7.0-r7.apk` (Linux/macOS). It must equal the hash above for r7. On Android, use a file-manager hash tool or `sha256sum` inside the app's terminal.
3. A mismatch (or any re-download from another site) = do not install. Release notes are the source of truth; if a future release lacks a checksum, treat that release as unverified until one is published.
4. Optional deep check of the signing certificate: `apksigner verify --print-certs` on a PC with Android build tools; the RSA-4096 cert SHA-256 must match the table above.

### 1.3 Trust Boundary Statement

Because this is an early-stage independent port (6 stars, ~1 week old at audit time, custom license) and its APK cannot be cross-checked against upstream ArtCraft checksums (none exist for Android): **do not store production credentials, corporate secrets, or private signing keys inside the app or its workspace**, keep any GitHub PAT scoped to a single workspace repo (Part 7.6), and review each future release note before updating in place.

---

## 2. Architecture — What the APK Actually Is

All facts in this section come from the repository's README (read directly) and release notes.

```
[Native GPU Studio]  libcraft_anything_app.so — upstream crates/ui-egui + eframe + wgpu on CraftNativeActivity
        ↕ lock-free JNI bridge (WindowInsets, IME, SAF pickers)
[Android Java Host]  com.ca.ide — Java 17, IME, SAF/APK bridge, OTA updater, ForegroundService (CoreServerService)
        ↕ in-process Rust Arc<Engine>
[Craft Engine]       335+ pure-Rust tools, Clean-Room/Deep seal, immutable Evidence Ledger (ev_...)
        ↕ EngineHost → stdio/HTTP MCP + skills
[AI Agent Loop]      built-in Rust crates/ai — FreeGatewayModel + 1-tap OAuth + BYOK, streaming SSE + tool consent
        ↕ direct Linux kernel execve()
[Bionic Userspace]   /data/user/0/com.ca.ide/files/usr — Ghidra 12.1.4 ARM64 + OpenJDK 21, Godot 4, Rust/Clang (ca-box), rg, git
```

Key verified engineering facts:

- **Zero PRoot / zero Electron / zero Termux dependency / zero Gradle.** ARM64 binaries execute via kernel `execve()` directly; the embedded Bionic userspace is extracted by a Rust JNI bootstrap (`libca_bootstrap.so`) using `mmap ZIP_STORED + Zstd + SHA-256 + ELF fixup` (~2 s cold extract, <1 ms warm).
- **10-byte package prefix parity:** `com.ca.ide` (production) and `com.ca.dev` (side-by-side dev) are exactly 10 bytes like `com.termux`, preserving binary path-length parity under `/data/user/0/com.ca.ide/files/usr`.
- **Authentic upstream UI:** the exact upstream `CraftApp` (`crates/ui-egui`) runs in-process; 18 UI languages (incl. full Arabic with harfrust cursive shaping + UAX #9 BiDi), WCAG AA tokens, 268 automated geometry tests, Android 9→16 `ForegroundService` fixes, DisplayCutout / 3-button-nav handling.
- **Two build editions:** production `com.ca.ide` (RSA-4096 release keystore, v1+v2+v3 signatures) and dev `com.ca.dev` (local debug keystore). Zero-Gradle pipeline: cargo → `aarch64-linux-android` → strip → `python build.py` (aapt/javac/d8/zipalign/apksigner; Python 3.14 `compression.zstd`).
- **Repository layout (verified):** `app/src/main` (Java host) · `build.py` · `build/tools` · `config/app.env` (canonical package identity) · `core/{certs,prebuilt,seed,tools}` (stripped `libcraft_anything_app.so`, `craft-anything-cli`, native Ghidra 12.1.4 ARM64 `decompile`/`sleigh` ELF64s) · `dist/` (gitignored APK output) · `docs/assets` · `env/` (`bootstrap.tar.zst` + `ca-box` multicall userspace) · `patches/` (upstream Android ARM64 GPU/OAuth/FreeGateway patches) · `tools/` (android.jar, r8.jar, JNI bootstrap).

---

## 3. Capability Inventory

### 3.1 Tool counts (three distinct numbers — never mix them)

| Layer | Count | Source |
|---|---|---|
| Upstream engine (`storytold/craft-anything` v0.7.0) | **320 tools** — "each one a CLI command and an MCP tool" (300 in the engine + AI/setup layers) | upstream README (read directly) |
| Yhoanes marketplace plugin bundle | **335+ tools** via `craft-anything-cli` + `craft-plus-mcp` LSE | APK README + r6 release notes |
| Earlier plugin generation | 302 (v0.4.0-r8) | sibling-plugin history — **historical only** |

Always trust the app's own output over any document: run `craft-anything-cli commands` inside the app to list what *your* installed build actually exposes.

### 3.2 Target formats (static dissection, Clean-Room & Deep)

Native binaries **ELF / PE / Mach-O**; Android **APK / DEX / resources** (with 1-tap selection of apps installed on the device); **.NET & NativeAOT**; **WASM**; **JVM `.class`/`.jar`**; **JS/Electron/asar**; **Unity (IL2CPP / AssetBundles)**; **Unreal (`.pak` / IoStore)**; **Godot `.pck`**; **GameCube/Wii `.dol`**; **UF2/ESP32 firmware**; archives; **PCAP**; **HAR**. Upstream adds websites, packet captures, databases. Every result is an evidence record with confidence/coverage/limitations; oversized outputs page via `core_evidence_browse`.

### 3.3 Verified on-device plugin catalog (17 plugin dirs under `plugins/` in `Yhoanes/antigravity-android-plugins`)

Verified directory names: `agy-adb-bridge`, `agy-device-hub`, `agy-office-studio`, `agy-remotion`, `agy-video-studio`, `android-cli-plugin`, `artex-audit`, `artex-defense`, `artex-recon`, `chrome-devtools-plugin`, `cli-anything`, `craft-anything`, `game-studio`, `github`, `peakcut`, `science`, `unity-android`. Capabilities per the app README (v0.7.0-r7):

| Plugin | Ver | On-device role | 4 GB Redmi 15C call |
|---|---|---|---|
| **Craft Anything + Ghidra** | craft-anything.zip, 14.7 MB | 335+ Rust MCP tools; optional 1-tap Ghidra 12.1.4 + OpenJDK 21 | **Install (skip local Ghidra)** |
| **GitHub MCP** | v2.1.1 | 91 native ARM64 GitHub tools (repos, PRs, issues, Actions logs, security alerts) + Bionic OAuth | **Install — your cloud remote control** |
| **AGY Office Studio** | v1.0.0 | 12 pure-Rust tools: .docx/.xlsx (live formulas)/.pptx/PDF 1.4 (APA 7/IEEE/Vancouver) | **Install (lightweight)** |
| **CLI-Anything Studio & Hub** | v1.0.0 | 10 Rust tools + `cli-hub v0.4.1`, 103+ agent-native CLIs | Optional (hub download grows) |
| **AGY ADB Bridge** | v1.0.1 | Wireless ADB 6-digit pairing, `127.0.0.1:5555` offline TCP, no Shizuku app needed; 2 s Shizuku fallback | Install if you sideload/OTA |
| **Chrome DevTools MCP** | v2.0.0 | Headless ARM64 Chromium on CDP: DOM, network, screenshots, a11y, Core Web Vitals | **Avoid on 4 GB — offload** |
| **Game Studio 2D/3D** | v2.0.0 | 16 Rust tools + GDExtension (C++/Rust) compiler + offline signed APK builder, Godot 4, Vulkan profiler | **Offload exports** |
| **Unity Studio Android** | v1.0.0 | 13 Rust tools + Unity CLI 1.0.0, Unity 6.3 LTS URP scaffolding, GameCI | **Offload builds** |
| **AGY Video Studio 3D** | v3.0.2 | 18 Rust tools + **Blender 5.0.0 Headless** (Cycles + OpenImageDenoise), 48 kHz Rust DSP, `h264_mediacodec` 60 FPS | **Offload rendering** |
| **Remotion Studio Android** | v1.0.1 | 10 Rust tools + Remotion 4.0.544 (Headless Chromium + GPU H.264, React/TS) | **Offload rendering** |
| **PeakCut Pro** | v1.0.0 | 12 Rust tools: live clipping, 9:16, `auto_face` tracking, offline sherpa-onnx | Avoid during builds |
| **ARTEX Security Suite** | v1.0.0 ×3 | artex-audit (SQLite WAL + `127.0.0.1:8787`), artex-recon (SPA/RBAC/Shadow API), artex-defense (Sigma, Suricata, MITRE ATT&CK v16) | Install individually, small |
| **AGY Device Hub** | v1.0.0 | 14 Rust tools: cross-device rescue (LAN/Tailscale/USB OTG/UART) | Optional |
| **Android CLI plugin** | v1.0.16625373 | On-device `android` CLI: devices, layout, screen capture, install, shell via Shizuku `rish` | Optional |

The APK's `Settings → Plugins` screen syncs this catalog live and installs each as a SHA-256-verified native ARM64 MCP server.

### 3.4 AI backends (verified from APK README + release notes + upstream README)

- **Zero-login (works immediately):** `Free Models` → `kilo-auto/free` (*Auto Free · Smart Router*) backed by `FreeGatewayModel` — pure-Rust failover across 8 verified 0-cost tool-calling models (up to 1M context), switching transparently on `422` daily caps / `429` rate limits, for both Agent Chat and autonomous Study→Build→Check→Refine builds.
- **1-tap browser OAuth:** OpenCode (Zen Free & Go), OpenRouter, GitHub Copilot (GPT-4.1, Claude Sonnet 4, Gemini 2.5 Pro) via Device-Code + RFC 7636 S256 PKCE; 1-tap Google AI Studio (Gemini) clipboard setup.
- **BYOK:** Anthropic, OpenAI, Gemini, OpenRouter, and LAN/local OpenAI-compatible servers (Ollama, LM Studio, llama.cpp, vLLM).
- **Upstream CLI-agent support (desktop lineage, partially reachable on Android via patches):** Claude Code first-class; Codex adapter exists upstream but is flagged unverified; Copilot CLI and Grok Build via ACP; Kimi Code CLI (ACP, not yet run live); other ACP agents (Gemini CLI, Qwen Code, opencode, goose, Hermes, Maki, Devin — Maki and Devin verified live upstream).

---

## 4. Total-Noob Master User Manual (Zero to First Verified Rebuild)

No root, no PC, no Termux, no Docker required for the core studio. Follow steps in order.

### Step 1 — Pre-flight checks (5 minutes)

1. **Storage:** keep ≥ 2 GB free on the phone (85 MB APK + extracted Bionic runtime; leave headroom for projects). You are *not* installing Ghidra/engines locally — that's the cloud's job (Part 7).
2. **Read the repo first:** open https://github.com/Yhoanes/craft-anything-android in your browser; check the README, LICENSE, NOTICE, and the latest release's checksum table.
3. **Download** `CraftAnything-v0.7.0-r7.apk` from the Releases page **only**, verify SHA-256 (Part 1.2).

### Step 2 — Install

- Tap the APK → allow *Install unknown apps* for your browser/file manager → install.
- From a PC instead: `adb install -r CraftAnything-v0.7.0-r7.apk`.
- On-device silent install (optional): Shizuku `rish -c "pm install -r /sdcard/Download/CraftAnything-v0.7.0-r7.apk"` or the AGY ADB Bridge plugin.

### Step 3 — First launch (the app works with zero accounts)

1. Choose layout: **Beginner (Simple)** guided 4-step page, or **Full Workbench (Advanced)** — both drive the same engine; you can switch later.
2. Leave **Free Models (`Auto Free · Smart Router`)** selected — zero login, zero key, zero terminal. This alone makes the app usable on day one.
3. Optional sign-ins (Settings → AI): 1-tap browser OAuth for **OpenCode**, **OpenRouter**, or **GitHub Copilot**; 1-tap Google AI Studio key paste; or BYOK key. If you use a paid key, set a provider spending cap while learning.
4. **Keep the Clean room seal ON** (top ribbon). Clean room = the engine reads *nothing inside* the target — only what a visitor sees (screenshots, visible text, measured layout, colors, fonts, spacing, menus; three widths: 1440/768/390 CSS px). **Deep** = full internals (code, disassembly, decompiled C, hex, call graphs). Switch to Deep only for software you own or are authorized to inspect.
5. Set your Android workspace folder when prompted (Settings → General).

> ⚠️ **Critical:** Clean room is a *tool-invocation policy inside the engine*, not an OS sandbox. Any connected coding agent still executes with your app's permissions. Upstream's own docs say this explicitly, and Claude Code integration passes `--disallowedTools` and routes approvals through `core_person_ask` — a builder can tighten permissions, never loosen them.

### Step 4 — The 4-stage loop you will actually use

```
[1 STUDY] ──► [2 BUILD] ──► [3 CHECK] ──► [4 READY] ──► (refine prompt → loops back)
 inspection    agent writes   compare vs    play/preview/
 + evidence    new project    original      request changes
```

- **Simple mode:** pick Website / App / Game, paste a URL or pick a file, describe what you want, press Start. Progress shows in plain words; approval cards ask before anything risky; **Check** reports a similarity score and mismatches (websites: 3 widths).
- **"Just look inside"** (Simple mode) studies a target in Deep mode without building anything.
- **Advanced mode:** Ctrl/Cmd+K tool palette, functions, strings, pseudo-C, disassembly, hex, call graphs, evidence, unknowns, jobs, logs, agent console.

### Step 5 — What lands on disk (project anatomy — verified upstream fact)

Every project folder (default root: `Documents/Craft Anything`; change in Settings → General) contains:
- `craft.json` — your request, target, status, full history
- `capture/` — evidence recorded during Study
- `app/` — the generated project (agent writes here)
- `checks/` — each comparison against the original
- `investigation.cany/` — structured evidence store
- `inbox/` — open questions awaiting your decision

This is plain text on shared storage — git-friendly by design, which is exactly what makes Part 7 work.

### Step 6 — Verify your install (read the output, don't just trust exit codes)

Inside the app's terminal:
```bash
craft-anything-cli doctor      # checks install, coding agents, engines — READ EVERY LINE
craft-anything-cli commands    # lists YOUR installed toolset (counts vary by version — trust this)
craft-anything-cli --version
```
Upstream warns `doctor` can exit 0 while a builder is still unsigned-in; the output text matters more than the code.

### Step 7 — CLI & MCP reference (upstream-verified syntax)

```bash
# Every tool, grouped by toolset
craft-anything-cli commands

# Serve all tools as a stdio MCP server (what external agents connect to)
craft-anything-cli mcp

# Clean-room rebuild (default policy; no source read)
craft-anything-cli rebuild https://example.com "Recreate this website" 

# Deep, one-shot inspection of a target you own
craft-anything-cli --deep mcp --all-tools

# Bounded build rounds; continue an existing project without wiping it
craft-anything-cli rebuild - "A snake game in Rust" --rounds 1
craft-anything-cli rebuild https://example.com "Make the header blue" --continue-in "<project folder>"
craft-anything-cli rebuild - "Add a contact form" --project-folder "<your folder>" --existing edit

# Wire Craft Anything into a coding-agent app / register MCP for a client
craft-anything-cli setup --client claude_code --dry-run
craft-anything-cli setup --client claude_code --yes
craft-anything-cli doctor --client claude_code
```
MCP registration shape (for any MCP client):
```json
{ "mcpServers": { "craft-anything": { "command": "craft-anything-cli", "args": ["mcp"] } } }
```

### Step 8 — Plugins to install on a 4 GB phone (and which to skip)

1. **Install:** Craft Anything + Ghidra (you get all 335+ tools; **do NOT tap "Get Ghidra"**), **GitHub MCP** (91 tools — your bridge to Part 7), **AGY Office Studio** (native docs/spreadsheets/decks/PDF, zero Python).
2. **Install on demand:** AGY ADB Bridge (sideloading/OTA), ARTEX plugins (small), CLI-Anything (if you want the CLI hub).
3. **Do NOT install/run locally on this device:** Chrome DevTools MCP (headless Chromium), Game Studio exports, Unity Studio builds, AGY Video Studio's Blender, Remotion rendering, and **Settings → Engines → Get Ghidra** (OpenJDK 21 + Ghidra 12.1.4 + Godot 4 + Rust/Clang downloads). All of these are the offload set in Parts 5–7. The app's own README says 8–16 GB RAM is recommended for on-device Ghidra Deep analysis — your device has 4 GB.

### Step 9 — Updates (OTA)

`Settings → About → Check for Updates…` pulls signed releases from GitHub Releases and installs in place (via Shizuku/rish or Android's package installer) **without losing projects** — safe only because the signing certificate is identical across releases (Part 1.2). Before accepting an OTA, read the release note and confirm the cert SHA-256 is unchanged (`ab3d…c9b44`); a different cert means a fresh install decision, not an in-place upgrade.

### Step 10 — Copy-paste starter prompts (RAM-safe, license-safe)

**Prompt A — Clean-room website rebuild (zero local bloat):**
> Using Clean room mode only, study https://example.com at 1440, 768, and 390 CSS px. Measure layout, spacing, typography hierarchy, colors. Build a fresh responsive single-page HTML + CSS project in my workspace using completely original copy and placeholder graphics — do not read source code and do not copy logos/photos/text. Run 1 Check round and list every spacing delta above 4 px. Then save the project and give me a git-push-ready summary for my public cloud workspace.

**Prompt B — Lightweight on-device triage (<50 MB class Rust tools):**
> Use Deep mode on my own file ./sample.elf (I own it / have permission). Static tools only: headers, architecture, linked libraries, imports/exports, strings, section entropy. Do NOT launch Ghidra locally. Write a concise JSON summary to ./triage/sample_summary.json and stage it for commit so a cloud Ghidra job can decompile it later.

**Prompt C — Dispatch the cloud and fetch results (needs GitHub MCP plugin):**
> Using GitHub MCP: dispatch workflow "cloud-ghidra.yml" in my public repo <OWNER>/craft-cloud-workspace with inputs target_path="triage/sample.elf" and job_id="sample-001". Poll run status every 60 seconds (no tight loops). On failure, summarize the Actions log error. On success, give me the release asset URL and the Pages report link.

**Prompt D — Safety-first hygiene prompt (prepend to anything that builds):**
> Before any file modification or dependency install: explain in plain English what you will run; never auto-run install scripts (prefer `npm install --ignore-scripts`); confirm no API keys, tokens, or private files are staged before pushing to my public repo.

---

## 5. Hardware Forensics: Xiaomi Redmi 15C 4G (4 GB RAM)

### 5.1 Verified platform profile

| Spec | Redmi 15C 4G (your SKU) | Source-verified |
|---|---|---|
| SoC | MediaTek **Helio G81 Ultra** (MT6769-class, 12 nm) | mi.com global specs; DeviceSpecifications |
| CPU | 2× Cortex-A75 @ 2.0 GHz + 6× Cortex-A55 @ 1.7 GHz (8-core) | DeviceSpecifications; Wikipedia |
| GPU | ARM **Mali-G52 MC2** | mi.com; Wikipedia |
| RAM | **4 GB LPDDR4X** (4/6/8 GB SKUs exist) | mi.com ("LPDDR4X + eMMC 5.1, 4GB + 128GB"); Wikipedia |
| Storage | **128 GB eMMC 5.1** | mi.com |
| Display / battery | 6.9″ HD+ (720×1600) 120 Hz IPS; 6000 mAh, 33 W | GSMArena; DeviceSpecifications |
| OS | Android 15 / HyperOS 2 era | Smartprix; GSMArena |
| 5G sibling (reference) | Dimensity 6300, Mali-G57 MC2, UFS 2.2 | Wikipedia |

The eMMC 5.1 bus is half-duplex (read *or* write, not both) with ~11–13k 4K random IOPS class behavior — an order of magnitude below UFS 2.2 for the small-file I/O storms that compilers and browser engines generate. HyperOS's "Memory Extension" (virtual RAM on eMMC) trades flash wear and latency for headroom; treat it as an anti-OOM cushion (set it small, e.g. 2 GB), never as working memory for engines.

### 5.2 Does the device meet the app's requirements? (app README, verified)

| App requirement (README) | Redmi 15C 4G | Verdict |
|---|---|---|
| Android 9+ (API 28), recommended 12–16 | Android 15 / HyperOS 2 | ✅ |
| arm64-v8a CPU | ARMv8-A (Cortex-A75/A55) | ✅ (below the README's *recommended* SoC tier: SD 870 / 8 Gen 1 / Tensor G2 / Dimensity 9000+) |
| GPU: OpenGL ES 3.1 / Vulkan 1.1 (wgpu) | Mali-G52 MC2 supports GLES 3.2 / Vulkan 1.1 | ✅ (weak for sustained heavy 3D) |
| RAM: **4 GB minimum**; 8–16 GB recommended for on-device Ghidra Deep | 4 GB | ✅ minimum only — **exactly the trigger for Part 7** |
| Free storage: 500 MB minimum; 4 GB+ if installing engines | 128 GB eMMC (manage free space) | ✅ base; ❌ for local engine installs |
| Root | Not required | ✅ |

Practical implication: after HyperOS overhead, expect roughly 1.2–1.8 GB usable free RAM (estimate). The Rust studio UI + lightweight tools fit comfortably; JVM-based Ghidra, Chromium, compilers, and renderers do not — and HyperOS's Low Memory Killer will evict background processes well before your workflow finishes.

### 5.3 Phone-side hygiene settings (do these once)

1. **Lock the app in Recents** (tap app icon → lock) and exempt it from battery optimization — prevents HyperOS killing an active MCP/network session mid-dispatch.
2. Keep **Memory Extension small** (≈2 GB) — emergency buffer only.
3. Periodically clear `/sdcard/Download` of finished `.tar.gz`/`.apk` artifacts; permanent history lives in GitHub Releases (Part 7).

---

## 6. Heavy-Capability Identification — What Must NOT Run on the Redmi 15C

Each item below is a real, named capability of the APK/plugin ecosystem (verified in Part 3), with the reason it exceeds a 4 GB / eMMC device and where it goes instead.

1. **On-device Ghidra 12.1.4 + OpenJDK 21 headless decompilation** (`Settings → Engines → Get Ghidra`; native ARM64 `decompile` + `sleigh`). JVM heap scales with the binary; the app's own README recommends 8–16 GB RAM for this. On 4 GB you risk OOM kills, multi-second UI freezes, and eMMC thrash from the analyzer's small-file I/O. → **Offload** (Workflow 1).
2. **Native Rust / Clang compilation** (`ca-box` provisioning of `cargo`/`rustc`/`clang`; large crates like `egui`/`wgpu` with LTO). Link stages spike multi-GB RAM and hammer eMMC with 4K writes while reading headers — the exact pattern half-duplex eMMC cannot overlap. 2× A75 cores thermal-throttle under sustained load. → **Offload** (Workflow 2).
3. **Godot 4 Android Editor + GDExtension builds + offline signed-APK export** (Game Studio 2D/3D). Editor + import + export chains spike memory and disk. → **Offload exports; keep small script edits local.**
4. **Headless Chromium automation** (Chrome DevTools MCP; Remotion compositor). Chromium + wgpu UI together exceed the free-RAM envelope; HyperOS kills backgrounded tabs/pages mid-capture. → **Offload** (Workflow 3).
5. **Blender 5.0.0 Headless Cycles + OpenImageDenoise / Remotion 60 FPS video** (AGY Video Studio 3D v3.0.2, Remotion v1.0.1). Denoising and H.264 encodes are desktop-class sustained CPU/RAM loads. → **Offload; phone previews the result.**
6. **Unity 6.3 LTS / Unreal-scale asset dissection and GameCI builds** (Unity Studio v1.0.0). IL2CPP metadata dumps and CI build graphs exceed available RAM on large projects. → **Offload builds; lightweight `pck`/metadata triage can stay local.**
7. **Large-binary / firmware dissection at scale** (huge APKs, multi-DEX, ESP32/UF2 dumps, PCAP sets, Unity AssetBundle trees). Even "static" Rust tools hold big symbol tables and call graphs in RAM; the phone's envelope runs out on large inputs. → **Stage small inputs locally; run full analysis in the cloud** (Workflow 1 with runner-side extraction).
8. **Multi-round autonomous Check loops / parallel agent swarms** (`--rounds N` build-test-diff cycles, multiple concurrent MCP servers). Multiplied resident processes get killed on app switch under HyperOS. → **Cap local agents at 1; fan out matrix jobs in Actions.**
9. **On-device local LLM inference** (GGUF/Ollama-class BYOK backends). Sustained memory-bandwidth loads a 4 GB LPDDR4X device cannot serve. → Use cloud APIs or Free Models.

**Keep local (verified safe fits):** studio UI + prompt editing · 335+ lightweight Rust static-triage tools on small inputs · GitHub MCP dispatch/monitoring · AGY Office Studio document generation · git staging/commits · result viewing.

### Local vs. Cloud classification matrix

| Workflow | RAM/disk profile | Redmi 15C 4G | Execution target |
|---|---|---|---|
| Studio UI, prompts, project management | <150 MB | ✅ Local | Phone (egui/wgpu) |
| Static triage, small ELF/APK/WASM/.pck inputs | <50 MB class | ✅ Local | Phone (Rust MCP tools) |
| GitHub MCP, git, REST dispatch | Network-bound, tiny | ✅ Local | Phone |
| AGY Office Studio docs | Lightweight Rust | ✅ Local | Phone |
| Ghidra 12.1.4 headless decompile | ~450 MB install + 2–12 GB JVM heap | ❌ | Actions `ubuntu-latest` (16 GB) — Workflow 1 |
| Rust/Clang builds | 3–8+ GB, 4K I/O storms | ❌ | Actions `ubuntu-24.04-arm` (16 GB) — Workflow 2 |
| Chromium visual audits | 0.6–1.5+ GB | ❌ | Actions + Pages — Workflow 3 |
| Godot/Unity/Blender/Remotion exports | Multi-GB, sustained | ❌ | Actions (same skeleton as W2/W3) |
| Large firmware/APK deep dissection | 1–6+ GB peaks | ❌ | Actions (W1) |
| Interactive debugging shell | 4–8 GB | ❌ | Codespaces 2-core (free quota) |
| Parallel swarms / long Check loops | Multiplied RAM | ⚠️ cap 1 agent | Actions matrix jobs |

---

## 7. Ultimate Master Zero-Cost GitHub Offload Blueprint

### 7.1 Verified free-tier budget (official docs, checked 2026-12-30)

| Resource | Free allowance | Verified detail |
|---|---|---|
| Standard runners on **public** repos | **Free & unlimited minutes** — "Use of the standard GitHub-hosted runners is free and unlimited on public repositories" | docs.github.com runners reference |
| Ubuntu x64 (`ubuntu-latest`, `ubuntu-24.04`, `ubuntu-26.04`) | 4 vCPU · **16 GB RAM** · 14 GB SSD | same |
| Ubuntu ARM64 (`ubuntu-24.04-arm`, `ubuntu-26.04-arm`) | 4 vCPU · **16 GB RAM** · 14 GB SSD | same — matches your phone's architecture |
| `ubuntu-slim` | 1 vCPU · 5 GB RAM · **15 min job timeout** | same |
| Job timeout (standard) | Plan-dependent (documented on Actions usage-limits; commonly 6 h on free) | runners page defers concurrency/limits to plan docs — treat 6 h as the working planning number |
| Actions cache | **10 GB per repo**, separate pool | billing docs |
| Actions artifacts | **500 MB** free storage (shared with Packages); billed by **GB-hours**, $0.25/GB-mo over; deleting artifacts stops future accrual, not accrued charges | billing docs |
| GitHub Releases assets | **2 GiB max per file**, up to **1,000 assets per release**, no total/bandwidth cap documented | releases docs |
| GitHub Pages | **1 GB site**, **100 GB/mo soft bandwidth**, 10 builds/hr (not applicable to Actions-built Pages) | Pages limits docs |
| Codespaces (personal) | **120 core-hours/mo + 15 GB-month storage** (2-core = 60 h; 4-core = 30 h; storage $0.07/GB-mo beyond) | Codespaces billing docs |
| REST API (authenticated) | 5,000 req/hr core | GitHub rate-limit docs |

**The golden $0 rules:** (1) publish every finished output as a **Release asset**, never as a long-lived Actions artifact; (2) set `retention-days: 1` on any artifact you do create (GB-hours still accrue while it exists); (3) never commit binaries/`node_modules`/APKs to git history; (4) cache toolchains in the 10 GB pool; (5) poll Actions at 30–60 s intervals, never tight loops.

### 7.2 Hybrid architecture

```
[Xiaomi Redmi 15C · 4 GB RAM]                        [Public repo: <you>/craft-cloud-workspace]
  Craft Anything studio (UI + 335+ Rust tools)          ├── .github/workflows/cloud-ghidra.yml        → 16 GB x64
  GitHub MCP plugin (91 tools) ────dispatch/monitor───►  ├── .github/workflows/cloud-rust-arm64.yml    → 16 GB ARM64
  triage/*.json + small sources ────────git push──────►  ├── .github/workflows/cloud-visual-audit.yml  → Chromium + Pages
                                                         ├── 10 GB cache (Ghidra zip · cargo · Playwright)
  download reports/APKs ◄──────Release assets (2 GiB)────┤
  view diffs in browser ◄──────GitHub Pages (100 GB/mo)──┘
```

### 7.3 Workspace repository layout (create it once, push from the phone)

```
craft-cloud-workspace/
├── targets/            # small, public-safe inputs (or just URLs in dispatch inputs)
├── triage/             # phone-produced JSON summaries (<50 MB-class tool output)
├── workspace/          # active clean-room project sources (from the app's project folder)
├── docs/               # Pages site root: index.html + audit/ screenshots + manifest.json
├── scripts/craft-dispatch.sh
└── .github/workflows/{cloud-ghidra,cloud-rust-arm64,cloud-visual-audit}.yml
```

A complete ready-to-push kit with all four files ships alongside this report (see the `craft-cloud-workspace-kit` files delivered with this document).

### 7.4 Workflow 1 — Cloud Ghidra 12.1.4 headless decompilation (16 GB RAM)

One-time setup: save the official Ghidra 12.1.4 ZIP URL from https://github.com/NationalSecurityAgency/ghidra/releases as repository variable **`GHIDRA_ZIP_URL`** (Settings → Secrets and variables → Actions → Variables). Ghidra's launcher honors the `MAXMEM` environment variable, which we set to 12 GB inside the runner's 16 GB.

```yaml
name: Cloud Ghidra 12.1.4 Headless Analysis
on:
  workflow_dispatch:
    inputs:
      target_path:
        description: "Repo path to a public-safe binary you are authorized to analyze"
        required: true
        type: string
      job_id:
        description: "Short label for the release output (e.g. sample-001)"
        required: true
        type: string

permissions:
  contents: write          # least privilege: only what publishing releases needs

jobs:
  decompile:
    runs-on: ubuntu-latest          # 4 vCPU / 16 GB RAM / free on public repos
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v4

      - name: Set up OpenJDK 21
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"

      - name: Cache Ghidra 12.1.4 (10 GB repo cache pool)
        id: cache-ghidra
        uses: actions/cache@v4
        with:
          path: /opt/ghidra
          key: ghidra-12.1.4-linux-x64

      - name: Download Ghidra (cache miss only)
        if: steps.cache-ghidra.outputs.cache-hit != 'true'
        env:
          GHIDRA_ZIP_URL: ${{ vars.GHIDRA_ZIP_URL }}
        run: |
          if [ -z "$GHIDRA_ZIP_URL" ]; then
            echo "::error::Set repo variable GHIDRA_ZIP_URL to the official Ghidra 12.1.4 zip URL" >&2; exit 1
          fi
          sudo mkdir -p /opt/ghidra && sudo chown "$USER" /opt/ghidra
          curl -fL "$GHIDRA_ZIP_URL" -o /tmp/ghidra.zip
          unzip -q /tmp/ghidra.zip -d /opt/ghidra && rm -f /tmp/ghidra.zip

      - name: Run headless analysis (MAXMEM=12G of the runner's 16 GB)
        run: |
          GHIDRA_DIR=$(find /opt/ghidra -maxdepth 1 -type d -name "ghidra_*" | head -n1)
          mkdir -p out ghidra_proj
          export MAXMEM=12G
          "$GHIDRA_DIR/support/analyzeHeadless" ./ghidra_proj "Job_${{ inputs.job_id }}" \
            -import "${{ inputs.target_path }}" \
            -analysisTimeoutPerFile 1200 \
            -log out/ghidra.log \
            -deleteProject
          tar -czf "ghidra-${{ inputs.job_id }}.tar.gz" out/

      - name: Publish to GitHub Release (2 GiB/asset; bypasses 500 MB artifact pool)
        env:
          GH_TOKEN: ${{ github.token }}
        run: |
          TAG="analysis-${{ inputs.job_id }}"
          gh release create "$TAG" "ghidra-${{ inputs.job_id }}.tar.gz" \
            --title "Ghidra Output: ${{ inputs.job_id }}" \
            --notes "Automated 16 GB RAM cloud analysis of ${{ inputs.target_path }}" \
            --latest=false || gh release upload "$TAG" "ghidra-${{ inputs.job_id }}.tar.gz" --clobber
```

`-deleteProject` keeps the 14 GB SSD clean; the log and any generated exports are the only survivors.

### 7.5 Workflow 2 — Native ARM64 Rust / Clang build (architecture-matched to your phone)

```yaml
name: Cloud Native ARM64 Rust Build
on:
  workflow_dispatch:
    inputs:
      package:
        description: "Crate to build (default: all)"
        required: false
        default: "all"
      release_tag:
        description: "Tag for the output release asset"
        required: true

permissions:
  contents: write

jobs:
  build-arm64:
    runs-on: ubuntu-24.04-arm       # 4 vCPU / 16 GB ARM64 — same ISA as the APK
    timeout-minutes: 60
    steps:
      - uses: actions/checkout@v4

      - uses: dtolnay/rust-toolchain@stable

      - name: Cache cargo (10 GB pool)
        uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry/index/
            ~/.cargo/registry/cache/
            ~/.cargo/git/db/
            workspace/target/
          key: arm64-cargo-${{ hashFiles('workspace/**/Cargo.lock') }}
          restore-keys: arm64-cargo-

      - name: Build release (native ARM64)
        working-directory: workspace
        run: |
          if [ "${{ inputs.package }}" = "all" ]; then
            cargo build --release --workspace
          else
            cargo build --release -p "${{ inputs.package }}"
          fi
          mkdir -p ../dist
          find target/release -maxdepth 1 -type f -executable -exec cp {} ../dist/ \;
          tar -czf "../build-arm64-${{ inputs.release_tag }}.tar.gz" -C ../dist .

      - name: Publish to GitHub Release
        env:
          GH_TOKEN: ${{ github.token }}
        run: |
          gh release create "${{ inputs.release_tag }}" "build-arm64-${{ inputs.release_tag }}.tar.gz" \
            --title "ARM64 Build ${{ inputs.release_tag }}" \
            --notes "Built on ubuntu-24.04-arm (4 vCPU / 16 GB RAM)" || \
          gh release upload "${{ inputs.release_tag }}" "build-arm64-${{ inputs.release_tag }}.tar.gz" --clobber
```

### 7.6 Workflow 3 — Headless Chromium 3-width visual audit + GitHub Pages

```yaml
name: Cloud Visual Audit (3 Screen Widths)
on:
  workflow_dispatch:
    inputs:
      target_url:
        description: "Public URL of the rebuilt site or Pages preview"
        required: true

permissions:
  contents: write

jobs:
  screenshot-matrix:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: "22"

      - name: Cache Playwright Chromium
        uses: actions/cache@v4
        with:
          path: ~/.cache/ms-playwright
          key: playwright-chromium-v1

      - name: Capture 390 / 768 / 1440 px screenshots
        env:
          TARGET_URL: ${{ inputs.target_url }}
        run: |
          mkdir -p docs/audit
          npm init -y >/dev/null 2>&1
          npm install --no-save --ignore-scripts playwright     # never auto-run install scripts
          npx playwright install chromium
          node -e '
            const { chromium } = require("playwright");
            (async () => {
              const browser = await chromium.launch({ args: ["--no-sandbox"] });
              for (const [label, w, h] of [["mobile",390,844],["tablet",768,1024],["desktop",1440,900]]) {
                const page = await browser.newPage({ viewport: { width: w, height: h } });
                await page.goto(process.env.TARGET_URL, { waitUntil: "networkidle", timeout: 45000 });
                await page.screenshot({ path: `docs/audit/${label}.png`, fullPage: true });
                await page.close();
              }
              await browser.close();
            })();
          '

      - name: Build mobile-friendly report page (docs/ = Pages root)
        run: |
          cat > docs/index.html << 'EOF'
          <!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
          <title>Craft Cloud Visual Audit</title>
          <style>body{font-family:system-ui;background:#0d1117;color:#e6edf3;padding:16px}img{max-width:100%;border:1px solid #30363d;border-radius:8px;margin-bottom:20px}</style>
          </head><body><h1>3-Width Clean-Room Visual Audit</h1>
          <h2>Mobile 390×844</h2><img src="audit/mobile.png" loading="lazy">
          <h2>Tablet 768×1024</h2><img src="audit/tablet.png" loading="lazy">
          <h2>Desktop 1440×900</h2><img src="audit/desktop.png" loading="lazy">
          </body></html>
          EOF

      - name: Commit report (Pages reads docs/ on main)
        run: |
          git config user.name  "github-actions[bot]"
          git config user.email "github-actions[bot]@users.noreply.github.com"
          git add docs/
          git diff --cached --quiet || git commit -m "audit: refresh 3-width screenshots"
          git push
```

Enable Pages once: repo **Settings → Pages → Source: Deploy from a branch → `main` / `/docs`**. Your report then lives at `https://<you>.github.io/craft-cloud-workspace/`, kept far under the 1 GB site cap by overwriting in place.

### 7.7 Phone-side dispatch (two supported paths)

**Path A — the app itself (recommended):** install the **GitHub MCP** plugin, run its OAuth setup, then use Starter Prompt C (Part 4, Step 10). The agent lists workflows, dispatches, polls run status, and reads logs through the 91 native tools.

**Path B — minimal shell script** (zero runtime overhead; keep the PAT in an environment variable or protected local file, never in git):

```bash
#!/usr/bin/env bash
# scripts/craft-dispatch.sh — dispatch a workspace workflow from the phone
set -euo pipefail
OWNER="YOUR_GITHUB_USER"
REPO="craft-cloud-workspace"
WORKFLOW="${1:-cloud-rust-arm64.yml}"     # cloud-ghidra.yml | cloud-rust-arm64.yml | cloud-visual-audit.yml
shift || true
: "${GH_PAT:?Export GH_PAT first: export GH_PAT=github_pat_...}"

# Build the JSON inputs payload with jq so quoting is always safe
INPUTS=$(jq -n --arg m "${MODE:-all}" --arg t "${TARGET:-}" --arg p "${PROMPT:-}" \
  --arg r "${RELEASE_TAG:-manual-$(date +%Y%m%d-%H%M)}" \
  '{package:$m, target_path:$t, prompt:$p, release_tag:$r,
    job_id:$r, target_url:$t}')

curl -sS -X POST \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${GH_PAT}" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/repos/${OWNER}/${REPO}/actions/workflows/${WORKFLOW}/dispatches" \
  -d "$(jq -n --arg ref main --argjson inputs "${INPUTS}" '{ref:$ref, inputs:$inputs}')"
echo "Dispatched ${WORKFLOW}. Monitor: https://github.com/${OWNER}/${REPO}/actions"
echo "Results land in: https://github.com/${OWNER}/${REPO}/releases"
```

PAT creation (fine-grained): github.com → Settings → Developer settings → Fine-grained tokens → **scope to `craft-cloud-workspace` only** → Permissions: *Actions: Read and write*, *Contents: Read and write* (for dispatches) — nothing else. Dispatched workflow files must exist on the default branch (`main`).

### 7.8 Daily operating loop

1. **Triage locally** (seconds): small inputs → the app's Rust tools; write `triage/*.json`.
2. **Stage & push**: copy project sources into `workspace/`, review staged files, commit, push (Bionic git in-app or GitHub MCP).
3. **Dispatch**: Prompt C / `craft-dispatch.sh` / GitHub web UI.
4. **Monitor politely**: 30–60 s polling (agent or `gh run watch`); never tight loops — you share 5,000 req/hr.
5. **Collect**: download the Release asset; view the Pages audit page in the phone browser.
6. **Iterate**: pull results back into the app and request refinements; repeat.
7. **Monthly hygiene**: delete stale prerelease tags, prune old workflow runs, keep `docs/` overwritten-in-place.

---

## 8. Security, Legal & Compliance Guardrails

- **Public means world-readable.** Everything pushed — code, `triage/*.json`, commit history, Pages reports, Release assets — is downloadable by anyone. No API keys, tokens, `.env` files, personal files, client contracts, or proprietary/licensed binaries. Dispatch inputs appear in run records — never pass secrets as inputs.
- **License compliance (BY-NC).** Use is personal/educational/research/non-commercial. You may not sell, paywall, or commercially bundle the APK or derivatives; keep LICENSE + NOTICE intact and attribution visible if you redistribute. Upstream engine remains MIT OR Apache-2.0 for its own code.
- **Reverse-engineering boundaries.** Upstream's own rule: inspect only software you own or are allowed to examine; the engine never bypasses DRM, logins, or anti-cheat; the agent is instructed not to copy logos/photos/text unless you confirm ownership. Clean room is a tool policy, not an OS sandbox — keep it ON for third-party targets.
- **Dependency hygiene.** The app asks before unfamiliar command kinds; prefer `npm install --ignore-scripts`; never "always allow" npm for projects whose dependencies you don't trust (upstream `pitfalls` guidance).
- **Actions security.** Stick to `workflow_dispatch` triggers you own; avoid `pull_request_target`/`workflow_run` checkout-and-execute patterns; keep `permissions: contents: write` only where publishing requires it.
- **Third-party APK caution.** Independent port, ~1 week old at audit: re-read each release note and checksum before OTA; restrict every PAT to the single workspace repo; don't paste provider API keys into public files.
- **GitHub ToS.** Releases/Pages are for project distribution, not general CDN/traffic arbitrage; keep offload usage to personal engineering workflows and re-check current terms if volume grows.

---

## 9. Verification & Maintenance Checklist

**Daily:** `doctor` output read line-by-line after any app update · Clean-room seal ON unless you own the target · 2 GB free storage · app locked in Recents during dispatch.
**Weekly:** release-notes diff for new APK versions (verify cert SHA-256 unchanged) · cache-hit confirmation on first cloud job of the week · `/sdcard/Download` cleanup.
**Monthly:** stale release-tag pruning · artifact list ≤ 500 MB pool · Codespaces stopped and storage < 15 GB-month · re-run the whole Part 1.2 checksum procedure on any APK you re-download.

**If something breaks:** the app's own `craft-anything-cli commands` output outranks every document (tool counts differ by version); upstream's `docs/pitfalls.md` and `docs/STATUS.md` are the canonical known-issues ledgers; file issues on the repo (1 open issue exists at audit time) or ask in Yhoanes's Discord (`BuMGkGCtBv`).

---

## 10. Sources (all inspected 2026-12-30)

1. `Yhoanes/craft-anything-android` — repo metadata, tree, README.md, LICENSE, NOTICE (GitHub REST API): https://github.com/Yhoanes/craft-anything-android
2. Releases v0.7.0-r7 & v0.7.0-r6 (checksums, cert SHA-256, feature notes): https://github.com/Yhoanes/craft-anything-android/releases
3. `Yhoanes/antigravity-android-plugins` — `plugins/` tree (17 plugins), `catalog.json` (162 KB, structure verified): https://github.com/Yhoanes/antigravity-android-plugins
4. Upstream `storytold/craft-anything` — README.md (320 tools, workflow, modes, project anatomy, downloads, license), `docs/` (cli.md, tools.md, claude-code.md, pitfalls.md, STATUS.md, ROADMAP.md), v0.7.0 nightlies: https://github.com/storytold/craft-anything
5. GitHub Docs — hosted runners (public free/unlimited; 4 vCPU/16 GB x64+ARM64; ubuntu-slim 15 min): https://docs.github.com/en/actions/reference/runners/github-hosted-runners
6. GitHub Docs — Releases (2 GiB/asset, 1,000 assets): https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases
7. GitHub Docs — Pages limits (1 GB site, 100 GB/mo, 10 builds/hr): https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits
8. GitHub Docs — Codespaces billing (120 core-hrs, 15 GB-mo): https://docs.github.com/en/billing/concepts/product-billing/github-codespaces
9. GitHub Docs — Actions billing (public free, 500 MB artifact pool, GB-hours, 10 GB cache): https://docs.github.com/billing/managing-billing-for-github-actions/about-billing-for-github-actions
10. Redmi 15C hardware: https://www.mi.com/global/product/redmi-15c/specs · https://www.devicespecifications.com/en/model/94cf6486 · https://en.wikipedia.org/wiki/Redmi_15C · https://www.gsmarena.com/xiaomi_redmi_15c_4g-14005.php · https://us.smartprix.com/mobiles/xiaomi-redmi-15c-4g-ppd1dvpuxwfd

*Unverified claims deliberately excluded: third-party "55k stars" aggregator figures for upstream; any commit-level or source-line-level internals; the linked GitHub Pages homepage (flag false at audit time).*
