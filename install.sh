#!/bin/bash
# claude-dash installer — sets up the CLI and the SwiftBar menu bar plugin.
# Safe to re-run: re-running updates an existing install in place.
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/alt144/claude-dash/main"
BIN_DIR="$HOME/bin"
DEFAULT_PLUGIN_DIR="$HOME/Library/Application Support/SwiftBar/Plugins"

info()  { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
fail()  { printf '\033[1;31mError:\033[0m %s\n' "$1" >&2; exit 1; }

[ "$(uname)" = "Darwin" ] || fail "claude-dash is macOS-only (it drives a SwiftBar menu bar plugin)."

command -v python3 >/dev/null 2>&1 || \
  fail "python3 not found. Install the Xcode Command Line Tools first: xcode-select --install"

# --- SwiftBar ---------------------------------------------------------------
if [ ! -d "/Applications/SwiftBar.app" ] && [ ! -d "$HOME/Applications/SwiftBar.app" ]; then
  if command -v brew >/dev/null 2>&1; then
    info "SwiftBar not found — installing via Homebrew..."
    brew install --cask swiftbar
  else
    fail "SwiftBar is not installed and Homebrew is unavailable.
Install SwiftBar manually from https://swiftbar.app, then re-run this script."
  fi
fi

# --- claude-dash script -----------------------------------------------------
mkdir -p "$BIN_DIR"
SCRIPT_SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)/claude-dash"
if [ -f "$SCRIPT_SRC" ]; then
  info "Installing claude-dash from local checkout..."
  cp "$SCRIPT_SRC" "$BIN_DIR/claude-dash"
else
  info "Downloading claude-dash..."
  curl -fsSL "$REPO_RAW/claude-dash" -o "$BIN_DIR/claude-dash"
fi
chmod +x "$BIN_DIR/claude-dash"

# --- SwiftBar plugin --------------------------------------------------------
PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -z "$PLUGIN_DIR" ]; then
  PLUGIN_DIR="$DEFAULT_PLUGIN_DIR"
  defaults write com.ameba.SwiftBar PluginDirectory -string "$PLUGIN_DIR"
fi
mkdir -p "$PLUGIN_DIR"

cat > "$PLUGIN_DIR/claude-dash.3s.sh" <<'EOF'
#!/bin/zsh
export PATH="$HOME/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
exec "$HOME/bin/claude-dash" --swiftbar
EOF
chmod +x "$PLUGIN_DIR/claude-dash.3s.sh"

info "Starting SwiftBar..."
open -a SwiftBar

info "Done. Look for the Claude session indicator in your menu bar."
echo "    CLI usage: claude-dash | claude-dash --watch | claude-dash --all"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "    Note: add $BIN_DIR to your PATH to use the CLI directly." ;;
esac
