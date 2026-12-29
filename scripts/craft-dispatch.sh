#!/usr/bin/env bash
# scripts/craft-dispatch.sh — dispatch a CraftAnything workspace workflow from the phone.
# Zero runtime deps beyond curl + jq. Keep GH_PAT in an env var, never in a file or git.
#
# Usage:
#   export GH_PAT=github_pat_...                 # fine-grained, scoped to this repo only
#   MODE=triage/sample.elf RELEASE_TAG=sample-001 ./craft-dispatch.sh cloud-ghidra.yml
#   RELEASE_TAG=build-001                        ./craft-dispatch.sh cloud-rust-arm64.yml
#   TARGET=https://example.com                   ./craft-dispatch.sh cloud-visual-audit.yml

set -euo pipefail

OWNER="${OWNER:-VuDube}"
REPO="${REPO:-CraftAnything}"
WORKFLOW="${1:-cloud-rust-arm64.yml}"
shift || true
: "${GH_PAT:?Export GH_PAT first: export GH_PAT=github_pat_...}"

# Safe JSON: every input is built with jq so quoting can never break the payload
INPUTS=$(jq -n \
  --arg package  "${MODE:-all}" \
  --arg target_path "${TARGET:-}" \
  --arg target_url  "${TARGET:-}" \
  --arg prompt      "${PROMPT:-Recreate visible layout as static HTML/CSS with original copy.}" \
  --arg job_id      "${RELEASE_TAG:-manual-$(date +%Y%m%d-%H%M%S)}" \
  --arg release_tag "${RELEASE_TAG:-manual-$(date +%Y%m%d-%H%M%S)}" \
  '{package:$package, target_path:$target_path, target_url:$target_url,
    prompt:$prompt, job_id:$job_id, release_tag:$release_tag}')

curl -sS -X POST \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${GH_PAT}" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/repos/${OWNER}/${REPO}/actions/workflows/${WORKFLOW}/dispatches" \
  -d "$(jq -n --arg ref main --argjson inputs "${INPUTS}" '{ref:$ref, inputs:$inputs}')"

echo "Dispatched ${WORKFLOW}."
echo "Monitor : https://github.com/${OWNER}/${REPO}/actions"
echo "Results : https://github.com/${OWNER}/${REPO}/releases"
echo "Pages   : https://${OWNER}.github.io/${REPO}/ (visual-audit reports)"
