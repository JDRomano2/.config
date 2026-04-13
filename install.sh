#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing .config from: $SCRIPT_DIR"

# --- Claude Code ---
# Set CLAUDE_CONFIG_DIR so Claude Code uses ~/.config/claude/
configure_claude() {
    local shell_name="$1"
    local rc_file="$2"
    local export_line='export CLAUDE_CONFIG_DIR="$HOME/.config/claude"'

    if [ -f "$rc_file" ] && grep -qF 'CLAUDE_CONFIG_DIR' "$rc_file"; then
        echo "  $shell_name: CLAUDE_CONFIG_DIR already set in $rc_file"
    elif [ -f "$rc_file" ]; then
        printf '\n# Claude Code config directory\n%s\n' "$export_line" >> "$rc_file"
        echo "  $shell_name: Added CLAUDE_CONFIG_DIR to $rc_file"
    fi
}

echo ""
echo "Configuring Claude Code..."

# Bash
configure_claude "bash" "$HOME/.bashrc"
configure_claude "bash" "$HOME/.bash_profile"

# Zsh
configure_claude "zsh" "$HOME/.zshrc"

# Fish (uses different syntax)
FISH_CONFIG="$HOME/.config/fish/config.fish"
if [ -f "$FISH_CONFIG" ] && grep -qF 'CLAUDE_CONFIG_DIR' "$FISH_CONFIG"; then
    echo "  fish: CLAUDE_CONFIG_DIR already set in $FISH_CONFIG"
elif [ -f "$FISH_CONFIG" ]; then
    printf '\n# Claude Code config directory\nset -gx CLAUDE_CONFIG_DIR ~/.config/claude\n' >> "$FISH_CONFIG"
    echo "  fish: Added CLAUDE_CONFIG_DIR to $FISH_CONFIG"
fi

# Migrate existing ~/.claude if present and ~/.config/claude is not yet populated
if [ -d "$HOME/.claude" ] && [ ! -f "$HOME/.config/claude/settings.json" ]; then
    echo "  Migrating existing ~/.claude to ~/.config/claude ..."
    cp -a "$HOME/.claude/." "$HOME/.config/claude/"
    echo "  Migration complete. You can remove ~/.claude once verified."
elif [ -d "$HOME/.claude" ]; then
    echo "  Note: Both ~/.claude and ~/.config/claude exist. Skipping migration."
fi

# --- Add future software setup below ---

echo ""
echo "Done. Restart your shell or run: source ~/.bashrc (or equivalent)"
