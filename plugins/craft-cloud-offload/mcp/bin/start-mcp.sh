#!/system/bin/sh
# start-mcp.sh — Craft Cloud Offload MCP server (stdio JSON-RPC 2.0, POSIX sh).
# Real implementation: dispatches GitHub Actions workflows and reads run/release
# state for the VuDube/CraftAnything cloud offload workspace via the GitHub REST API.
# Dependencies probed at startup: curl (PATH, /system/bin, $PREFIX/bin); GH_TOKEN env.
set -u

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OWNER="${CLOUD_OWNER:-VuDube}"
REPO="${CLOUD_REPO:-CraftAnything}"
API="https://api.github.com"

# --- dependency probing (hard guards, no stubs) -------------------------------
CURL_BIN=""
for c in "$(command -v curl 2>/dev/null)" /system/bin/curl "${PREFIX:-/data/user/0/com.ca.ide/files/usr}/bin/curl" /data/data/com.ca.ide/files/usr/bin/curl; do
    [ -n "$c" ] && [ -x "$c" ] && { CURL_BIN="$c"; break; }
done
if [ -z "$CURL_BIN" ]; then
    echo '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"curl not found. Install the GitHub MCP plugin or provide curl in PATH."}}'
    exit 1
fi
if [ -z "${GH_TOKEN:-}" ] && [ -z "${GITHUB_TOKEN:-}" ]; then
    echo '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"GH_TOKEN (or GITHUB_TOKEN) env var not set. Add it to the plugin env in Settings > Plugins."}}'
    exit 1
fi
TOKEN="${GH_TOKEN:-${GITHUB_TOKEN:-}}"

gh_api() { # method path [json_body]
    _m="$1"; _p="$2"; _b="${3:-}"
    if [ "$_m" = "POST" ]; then
        "$CURL_BIN" -sS -X POST -o /dev/null -w '%{http_code}' \
            -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
            -H "X-GitHub-Api-Version: 2022-11-28" -d "$_b" "$API$_p"
    else
        "$CURL_BIN" -sS -H "Authorization: Bearer $TOKEN" \
            -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28" "$API$_p"
    fi
}

json_field() { # <json> <key>  — extracts a quoted/unquoted scalar for a flat key
    _f=$(printf '%s' "$2" | tr -d '"')
    printf '%s' "$1" | sed -n "s/.*\"$_f\"[[:space:]]*:[[:space:]]*\"\{0,1\}\([^\",}\"]*\)\"\{0,1\}.*/\1/p" | head -n1
}

send() { printf '%s\n' "$1"; }

# --- tool implementations (real API calls) ------------------------------------
tool_list_workflows() {
    gh_api GET "/repos/$OWNER/$REPO/actions/workflows" | tr ',' '\n' \
        | sed -n 's/.*"name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/WF: \1/p; s/.*"path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/  path: \1/p; s/.*"state"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/  state: \1/p'
}

tool_dispatch() { # $1=workflow $2=mode $3=target $4=tag
    _wf="$1"; _mode="$2"; _target="$3"; _tag="$4"
    case "$_wf" in
        cloud-ghidra.yml)
            [ -n "$_target" ] && [ -n "$_tag" ] || { echo "ERROR: ghidra needs target=<path> and tag=<job_id>"; return 1; }
            _inputs="{\"target_path\":\"$_target\",\"job_id\":\"$_tag\"}" ;;
        cloud-rust-arm64.yml)
            [ -n "$_tag" ] || { echo "ERROR: rust build needs tag=<release_tag>"; return 1; }
            _inputs="{\"package\":\"${_mode:-all}\",\"release_tag\":\"$_tag\"}" ;;
        cloud-visual-audit.yml)
            [ -n "$_target" ] || { echo "ERROR: visual audit needs target=<url>"; return 1; }
            _inputs="{\"target_url\":\"$_target\"}" ;;
        *) echo "ERROR: unknown workflow '$_wf' (use cloud-ghidra.yml | cloud-rust-arm64.yml | cloud-visual-audit.yml)"; return 1 ;;
    esac
    _code=$(gh_api POST "/repos/$OWNER/$REPO/actions/workflows/$_wf/dispatches" "{\"ref\":\"main\",\"inputs\":$_inputs}")
    if [ "$_code" = "204" ]; then
        echo "Dispatched $_wf (HTTP 204). Monitor: https://github.com/$OWNER/$REPO/actions — results: /releases"
    else
        echo "ERROR: dispatch failed HTTP $_code"
    fi
}

tool_run_status() { # $1=run_id (optional)
    if [ -n "${1:-}" ]; then _u="/repos/$OWNER/$REPO/actions/runs/$1"; else _u="/repos/$OWNER/$REPO/actions/runs?per_page=5"; fi
    gh_api GET "$_u" | tr '{' '\n' | sed -n \
        's/.*"name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/RUN: \1/p; s/.*"status"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/  status: \1/p; s/.*"conclusion"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/  conclusion: \1/p; s#.*"html_url"[[:space:]]*:[[:space:]]*"\(https://github.com/'"$OWNER"'/'"$REPO"'/actions/runs/[^"]*\)".*#  url: \1#p' | head -24
}

tool_release_assets() { # $1=tag (optional → latest)
    if [ -n "${1:-}" ]; then _u="/repos/$OWNER/$REPO/releases/tags/$1"; else _u="/repos/$OWNER/$REPO/releases/latest"; fi
    gh_api GET "$_u" | tr ',' '\n' | sed -n \
        's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/RELEASE: \1/p; s/.*"browser_download_url"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/  asset: \1/p' | head -30
}

# --- MCP protocol loop ---------------------------------------------------------
TOOLS_LIST='{"tools":[{"name":"cloud_list_workflows","description":"List dispatchable GitHub Actions workflows in the CraftAnything offload workspace","inputSchema":{"type":"object","properties":{},"required":[]}},{"name":"cloud_dispatch","description":"Dispatch a heavy offload workflow: cloud-ghidra.yml (target=repo path, tag=job id), cloud-rust-arm64.yml (mode=crate or all, tag=release tag), cloud-visual-audit.yml (target=public URL)","inputSchema":{"type":"object","properties":{"workflow":{"type":"string"},"mode":{"type":"string"},"target":{"type":"string"},"tag":{"type":"string"}},"required":["workflow"]}},{"name":"cloud_run_status","description":"Get status/conclusion of the 5 most recent workflow runs, or one run by id","inputSchema":{"type":"object","properties":{"run_id":{"type":"string"}},"required":[]}},{"name":"cloud_release_assets","description":"List release assets of the newest release, or of a tag","inputSchema":{"type":"object","properties":{"tag":{"type":"string"}},"required":[]}}]}'

while IFS= read -r line; do
    [ -z "$line" ] && continue
    _id=$(json_field "$line" '"id"')
    _method=$(json_field "$line" '"method"')
    case "$_method" in
        initialize)
            send "{\"jsonrpc\":\"2.0\",\"id\":$_id,\"result\":{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{\"tools\":{}},\"serverInfo\":{\"name\":\"craft-cloud-offload\",\"version\":\"1.0.0\"}}}" ;;
        notifications/*|"") : ;;
        tools/list)
            send "{\"jsonrpc\":\"2.0\",\"id\":$_id,\"result\":$TOOLS_LIST}" ;;
        tools/call)
            _name=$(json_field "$line" '"name"')
            _wf=$(json_field "$line" '"workflow"'); _mode=$(json_field "$line" '"mode"')
            _tgt=$(json_field "$line" '"target"');   _tag=$(json_field "$line" '"tag"')
            _rid=$(json_field "$line" '"run_id"')
            case "$_name" in
                cloud_list_workflows) _out=$(tool_list_workflows) ;;
                cloud_dispatch)       _out=$(tool_dispatch "$_wf" "$_mode" "$_tgt" "$_tag") ;;
                cloud_run_status)     _out=$(tool_run_status "$_rid") ;;
                cloud_release_assets) _out=$(tool_release_assets "$_tag") ;;
                *) _out="ERROR: unknown tool $_name" ;;
            esac
            _esc=$(printf '%s' "$_out" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' '\n' | sed ':a;N;$!ba;s/\n/\\n/g')
            send "{\"jsonrpc\":\"2.0\",\"id\":$_id,\"result\":{\"content\":[{\"type\":\"text\",\"text\":\"$_esc\"}]}}" ;;
        *) [ -n "$_id" ] && send "{\"jsonrpc\":\"2.0\",\"id\":$_id,\"error\":{\"code\":-32601,\"message\":\"Method not found: $_method\"}}" ;;
    esac
done
