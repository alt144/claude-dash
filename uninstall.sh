#!/bin/bash
# claude-dash uninstaller — removes the CLI and the SwiftBar plugin.
# Leaves SwiftBar itself and your ~/.claude data untouched.
set -euo pipefail

PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || echo "$HOME/Library/Application Support/SwiftBar/Plugins")"

rm -f "$HOME/bin/claude-dash"
rm -f "$PLUGIN_DIR/claude-dash.3s.sh"

echo "claude-dash removed. SwiftBar itself was left installed."
