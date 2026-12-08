#!/usr/bin/env bash
# Wire this repo into the AI harnesses installed on this machine.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS="$REPO/skills"
AGENTS="$REPO/agents"
INSTRUCTIONS="$REPO/instructions"

DO_HERMES=0
DO_OPENCODE=0
DO_CLAUDE=0
DO_CODEX=0
CHECK=0
DRY=0

usage() {
  cat <<'EOF'
usage: scripts/link.sh [--hermes] [--opencode] [--claude] [--codex] [--all]
                       [--check] [--dry-run]

With no target flags, links the harnesses detected on PATH (Hermes, OpenCode).
--claude and --codex are opt-in because those config dirs may not exist yet.
EOF
}

if [ $# -eq 0 ]; then
  command -v hermes >/dev/null 2>&1 && DO_HERMES=1
  command -v opencode >/dev/null 2>&1 && DO_OPENCODE=1
  if [ "$DO_HERMES" -eq 0 ] && [ "$DO_OPENCODE" -eq 0 ]; then
    echo "no supported harness found on PATH; pass an explicit flag" >&2
    usage
    exit 1
  fi
fi

for arg in "$@"; do
  case "$arg" in
    --hermes) DO_HERMES=1 ;;
    --opencode) DO_OPENCODE=1 ;;
    --claude) DO_CLAUDE=1 ;;
    --codex) DO_CODEX=1 ;;
    --all) DO_HERMES=1; DO_OPENCODE=1; DO_CLAUDE=1; DO_CODEX=1 ;;
    --check) CHECK=1 ;;
    --dry-run) DRY=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown flag: $arg" >&2; usage; exit 1 ;;
  esac
done

run() {
  if [ "$DRY" -eq 1 ]; then
    printf 'DRY: %s\n' "$*"
  else
    "$@"
  fi
}

check() {
  echo "repo:        $REPO"
  echo "skills:      $(find "$SKILLS" -name SKILL.md | wc -l | tr -d ' ')"
  echo "agents:      $(find "$AGENTS" -maxdepth 1 -name '*.md' ! -name README.md | wc -l | tr -d ' ')"
  if command -v hermes >/dev/null 2>&1; then
    echo "hermes skill create_dir: $(hermes config get skills.create_dir 2>/dev/null || true)"
  else
    echo "hermes:      not installed"
  fi
  local cfg="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/opencode.jsonc"
  if [ -f "$cfg" ]; then
    echo "opencode cfg: $cfg"
    grep -E '"(skills|instructions)"' "$cfg" | sed 's/^/  /' || true
  else
    echo "opencode cfg: not found"
  fi
  [ -L "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents" ] && \
    echo "opencode agents symlink: $(readlink "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents")"
}

do_hermes() {
  if ! command -v hermes >/dev/null 2>&1; then
    echo "hermes not found; skipping"
    return
  fi
  run hermes config set skills.create_dir "$SKILLS"
  echo "hermes: skills.create_dir -> $SKILLS"
  echo "hermes: instructions are project-scoped; see adapters/hermes/README.md"
}

do_opencode() {
  local cfgdir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
  run mkdir -p "$cfgdir"

  # Link agent files individually: a directory symlink would also expose
  # README.md, which OpenCode would register as an agent named "README".
  if [ -L "$cfgdir/agents" ]; then
    run rm "$cfgdir/agents"
  fi
  run mkdir -p "$cfgdir/agents"

  local f
  for f in "$AGENTS"/*.md; do
    [ "$(basename "$f")" = "README.md" ] && continue
    run ln -sfn "$f" "$cfgdir/agents/$(basename "$f")"
  done

  if [ "$DRY" -eq 1 ]; then
    echo "DRY: python3 $REPO/scripts/opencode_config.py $REPO"
  else
    python3 "$REPO/scripts/opencode_config.py" "$REPO"
  fi
}

do_claude() {
  local dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  run mkdir -p "$dir/agents" "$dir/skills"
  local f s
  for f in "$AGENTS"/*.md; do
    [ "$(basename "$f")" = "README.md" ] && continue
    run ln -sfn "$f" "$dir/agents/$(basename "$f")"
  done
  shopt -s nullglob
  for s in "$SKILLS"/*/*/; do
    [ -f "${s}SKILL.md" ] || continue
    run ln -sfn "${s%/}" "$dir/skills/$(basename "$s")"
  done
  shopt -u nullglob
  echo "claude: agents + skills linked into $dir"
  echo "claude: for global instructions, see adapters/claude/README.md"
}

do_codex() {
  local dir="${CODEX_HOME:-$HOME/.codex}"
  run mkdir -p "$dir"
  if [ ! -e "$dir/AGENTS.md" ]; then
    run ln -sfn "$INSTRUCTIONS/global.md" "$dir/AGENTS.md"
    echo "codex: $dir/AGENTS.md -> instructions/global.md"
  else
    echo "codex: $dir/AGENTS.md exists; left untouched (see adapters/codex/README.md)"
  fi
  echo "codex: no native skill loader; reference skills by path from AGENTS.md"
}

if [ "$CHECK" -eq 1 ]; then
  check
  exit 0
fi

[ "$DO_HERMES" -eq 1 ] && do_hermes
[ "$DO_OPENCODE" -eq 1 ] && do_opencode
[ "$DO_CLAUDE" -eq 1 ] && do_claude
[ "$DO_CODEX" -eq 1 ] && do_codex

echo
echo "done. verify with: scripts/link.sh --check"
