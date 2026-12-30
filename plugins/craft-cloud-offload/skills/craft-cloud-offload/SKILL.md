# Skill: Cloud Offload Dispatch
Use the craft-cloud-offload MCP tools to run heavy work on free GitHub 16 GB runners instead of the phone:
1. `cloud_list_workflows` — see the three dispatchable workflows.
2. `cloud_dispatch` — ghidra: workflow=cloud-ghidra.yml, target=triage/<file>, tag=<job_id> · rust: workflow=cloud-rust-arm64.yml, mode=<crate|all>, tag=<release_tag> · visual audit: workflow=cloud-visual-audit.yml, target=<public URL>.
3. `cloud_run_status` — poll every 30-60 s (never tight loops; 5,000 req/hr shared quota).
4. `cloud_release_assets` — collect results (Releases, up to 2 GiB/asset); visual audits also publish to https://vudube.github.io/CraftAnything/.
Never pass secrets as workflow inputs; only analyze software you own or are authorized to inspect.
