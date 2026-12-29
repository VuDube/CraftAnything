# CraftAnything — Cloud Offload Workspace for Craft Anything Android (Redmi 15C 4G)

This repository is the **dedicated public offload workspace** described in the Master Forensic Report: your phone runs the lightweight Craft Anything for Android control plane, and this repo dispatches all heavy workloads to GitHub's free public-repo runners (4 vCPU / **16 GB RAM**, $0/month).

> 📘 The full forensic audit, master user manual, and offload blueprint that produced this workspace: **[docs/craft-anything-android-master-forensic-report.md](docs/craft-anything-android-master-forensic-report.md)**

## Files in this workspace

| File | Purpose |
|---|---|
| `.github/workflows/cloud-ghidra.yml` | On-demand Ghidra 12.1.4 headless decompilation (16 GB x64 runner, output → Release asset) |
| `.github/workflows/cloud-rust-arm64.yml` | Native ARM64 Rust/Clang builds (same ISA as your phone, output → Release asset) |
| `.github/workflows/cloud-visual-audit.yml` | Headless Chromium screenshots at 390/768/1440 px → GitHub Pages report |
| `scripts/craft-dispatch.sh` | Minimal phone-side dispatcher (curl + jq, no runtime deps) |
| `docs/craft-anything-android-master-forensic-report.md` | The verified forensic report & manual (evidence ledger, noob guide, hardware matrix, security guardrails) |

## One-time setup checklist

1. ✅ **Repo created & files pushed** — this repository already contains the workflows on `main`.
2. **Ghidra variable:** copy the official Ghidra 12.1.4 ZIP asset URL from <https://github.com/NationalSecurityAgency/ghidra/releases> → repo **Settings → Secrets and variables → Actions → Variables → New** → name `GHIDRA_ZIP_URL`.
3. **Pages:** repo **Settings → Pages → Deploy from a branch → `main` / `/docs`** (if not already enabled). The visual-audit workflow writes `docs/index.html` + `docs/audit/*.png`. Site URL once live: `https://vudube.github.io/CraftAnything/`.
4. **Fine-grained PAT** (only if using `craft-dispatch.sh` instead of the app's GitHub MCP plugin): scope to **this repo only**; permissions *Actions: Read and write* + *Contents: Read and write*. Keep it in an environment variable, never in a file or commit.
5. **On the phone:** in Craft Anything for Android, install the **GitHub (Local ARM64 MCP)** plugin from Settings → Plugins, complete its OAuth, and use the report's Starter Prompt C to dispatch/monitor jobs — or run `craft-dispatch.sh` from the app's terminal.

## Usage

```bash
# Ghidra decompile (target must already be committed to the repo, e.g. triage/sample.elf)
./scripts/craft-dispatch.sh cloud-ghidra.yml        # MODE=all TARGET=triage/sample.elf RELEASE_TAG=sample-001

# ARM64 build of sources committed under workspace/
./scripts/craft-dispatch.sh cloud-rust-arm64.yml    # RELEASE_TAG=build-001

# Visual audit of a public URL (usually dispatched from the app via GitHub MCP instead)
./scripts/craft-dispatch.sh cloud-visual-audit.yml  # TARGET=https://your-site.example
```

Results: **Releases** tab (archives up to 2 GiB/asset) and **Pages** (`https://vudube.github.io/CraftAnything/`).

## Directory conventions

```
CraftAnything/
├── targets/            # small, public-safe inputs (or just URLs in dispatch inputs)
├── triage/             # phone-produced JSON summaries (<50 MB-class tool output)
├── workspace/          # active clean-room project sources (from the app's project folder)
├── docs/               # Pages site root: index.html + audit/ screenshots + the forensic report
├── scripts/craft-dispatch.sh
└── .github/workflows/
```

## Rules baked into this workspace

- Outputs go to **Releases**, never long-lived artifacts (500 MB pool is billed by GB-hours; delete artifacts promptly if any are ever created).
- Least-privilege `permissions: contents: write` only where publishing requires it; `workflow_dispatch` only.
- Nothing secret ever enters this repo: public = world-readable, dispatch inputs appear in run records.
- Poll at 30–60 s intervals; never tight loops (5,000 authenticated REST requests/hour shared quota).
- Only analyze binaries you own or are authorized to inspect; keep Clean room ON for third-party targets.
