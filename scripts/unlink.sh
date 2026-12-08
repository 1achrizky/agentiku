#!/usr/bin/env bash
# Undo what scripts/link.sh did, without touching user-authored files.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AGENTS="$REPO/agents"
SKILLS="$REPO/skills"

DO_HERMES=0
DO_OPENCODE=0
DO_CLAUDE=0
DO_CODEX=0

usage() {
  cat <<'EOF'
usage: scripts/unlink.sh [--hermes] [--opencode] [--claude] [--codex] [--all]
EOF
}

if [ $# -eq 0 ]; then
  DO_HERMES=1
  DO_OPENCODE=1
fi

for arg in "$@"; do
  case "$arg" in
    --hermes) DO_HERMES=1 ;;
    --opencode) DO_OPENCODE=1 ;;
    --claude) DO_CLAUDE=1 ;;
    --codex) DO_CODEX=1 ;;
    --all) DO_HERMES=1; DO_OPENCODE=1; DO_CLAUDE=1; DO_CODEX=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown flag: $arg" >&2; usage; exit 1 ;;
  esac
done

if [ "$DO_HERMES" -eq 1 ] && command -v hermes >/dev/null 2>&1; then
  hermes config unset skills.create_dir 2>/dev/null || true
  echo "hermes: skills.create_dir unset"
fi

if [ "$DO_OPENCODE" -eq 1 ]; then
  cfgdir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
  cfg="$cfgdir/opencode.jsonc"
  latest="$(ls -1t "$cfg".bak.* 2>/dev/null | head -1 || true)"
  if [ -n "${latest:-}" ]; then
    cp "$latest" "$cfg"
    echo "opencode: restored $cfg from $latest"
  else
    echo "opencode: no backup found; left $cfg unchanged"
  fi
  if [ -L "$cfgdir/agents" ]; then
    rm "$cfgdir/agents"
    echo "opencode: removed agents directory symlink"
  elif [ -d "$cfgdir/agents" ]; then
    for f in "$AGENTS"/*.md; do
      [ "$(basename "$f")" = "README.md" ] && continue
      target="$cfgdir/agents/$(basename "$f")"
      [ -L "$target" ] && rm "$target"
    done
    echo "opencode: removed agent file symlinks"
  fi
fi

if [ "$DO_CLAUDE" -eq 1 ]; then
  dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  if [ -d "$dir/agents" ]; then
    for f in "$AGENTS"/*.md; do
      target="$dir/agents/$(basename "$f")"
      [ -L "$target" ] && rm "$target"
    done
  fi
  if [ -d "$dir/skills" ]; then
    shopt -s nullglob
    for s in "$SKILLS"/*/*/; do
      target="$dir/skills/$(basename "$s")"
      [ -L "$target" ] && rm "$target"
    done
    shopt -u nullglob
  fi
  echo "claude: removed agent/skill symlinks"
fi

if [ "$DO_CODEX" -eq 1 ]; then
  dir="${CODEX_HOME:-$HOME/.codex}"
  if [ -L "$dir/AGENTS.md" ] && [ "$(readlink "$dir/AGENTS.md")" = "$REPO/instructions/global.md" ]; then
    rm "$dir/AGENTS.md"
    echo "codex: removed AGENTS.md symlink"
  fi
fi
