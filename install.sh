#!/usr/bin/env bash
# Puts `build-tooling` on PATH and the locator skill where Claude Code finds it.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/bin" "$HOME/.claude/skills"
ln -sfn "$REPO/bin/build-tooling" "$HOME/.local/bin/build-tooling"
ln -sfn "$REPO/skills/locating-build-tooling" "$HOME/.claude/skills/locating-build-tooling"
echo "installed: ~/.local/bin/build-tooling, ~/.claude/skills/locating-build-tooling"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: add ~/.local/bin to PATH" ;; esac
