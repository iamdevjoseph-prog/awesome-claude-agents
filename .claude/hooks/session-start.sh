#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

mkdir -p "$HOME/.claude/agents"

TARGET="$HOME/.claude/agents/awesome-claude-agents"
SOURCE="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}/agents"

if [ -L "$TARGET" ]; then
  rm "$TARGET"
fi

ln -sf "$SOURCE" "$TARGET"

echo "Agents installed: $TARGET -> $SOURCE"
