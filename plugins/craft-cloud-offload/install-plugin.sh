#!/system/bin/sh
# install-plugin.sh — installs Craft Cloud Offload into ~/.gemini/config/plugins/<slug>.
set -eu
SRC_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
HOME="${HOME:-/data/user/0/com.ca.ide/files}"
TARGET="$HOME/.gemini/config/plugins/craft-cloud-offload"
mkdir -p "$HOME/.gemini/config/plugins"
[ "$SRC_DIR" != "$TARGET" ] && { rm -rf "$TARGET"; mkdir -p "$TARGET"; cp -R "$SRC_DIR"/. "$TARGET"/; }
chmod 0755 "$TARGET/install-plugin.sh" "$TARGET/mcp/bin/start-mcp.sh" 2>/dev/null || true
echo "Installed to $TARGET — add GH_TOKEN to the plugin env (Settings > Plugins), then restart MCP."
