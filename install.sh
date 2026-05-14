#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_SOURCE="$REPO_DIR/agents"
CLAUDE_AGENTS_DIR="$HOME/.claude/agents"
INSTALL_TARGET="$CLAUDE_AGENTS_DIR/awesome-claude-agents"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${GREEN}[+]${NC} $*"; }
warn()    { echo -e "${YELLOW}[!]${NC} $*"; }
error()   { echo -e "${RED}[x]${NC} $*" >&2; exit 1; }

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install Awesome Claude Agents into ~/.claude/agents/

Options:
  --copy      Copy files instead of symlinking (no auto-updates)
  --uninstall Remove the installed agents
  -h, --help  Show this help message
EOF
}

COPY_MODE=false
UNINSTALL=false

for arg in "$@"; do
  case "$arg" in
    --copy)      COPY_MODE=true ;;
    --uninstall) UNINSTALL=true ;;
    -h|--help)   usage; exit 0 ;;
    *) error "Unknown option: $arg" ;;
  esac
done

if [ "$UNINSTALL" = true ]; then
  if [ -e "$INSTALL_TARGET" ] || [ -L "$INSTALL_TARGET" ]; then
    rm -rf "$INSTALL_TARGET"
    info "Uninstalled: $INSTALL_TARGET"
  else
    warn "Nothing to uninstall at $INSTALL_TARGET"
  fi
  exit 0
fi

if [ ! -d "$AGENTS_SOURCE" ]; then
  error "Agents directory not found at $AGENTS_SOURCE"
fi

mkdir -p "$CLAUDE_AGENTS_DIR"

if [ -e "$INSTALL_TARGET" ] || [ -L "$INSTALL_TARGET" ]; then
  warn "Existing installation found at $INSTALL_TARGET — replacing it"
  rm -rf "$INSTALL_TARGET"
fi

if [ "$COPY_MODE" = true ]; then
  cp -r "$AGENTS_SOURCE" "$INSTALL_TARGET"
  info "Copied agents to $INSTALL_TARGET"
else
  ln -s "$AGENTS_SOURCE" "$INSTALL_TARGET"
  info "Symlinked agents to $INSTALL_TARGET"
fi

AGENT_COUNT=$(find -L "$INSTALL_TARGET" -name "*.md" | wc -l | tr -d ' ')
info "Installed $AGENT_COUNT agents"
info "Run 'claude /agents' to verify"
