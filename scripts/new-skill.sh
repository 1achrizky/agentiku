#!/usr/bin/env bash
# Scaffold a new skill. Usage: scripts/new-skill.sh <category> <name> "description"
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ $# -lt 3 ]; then
  echo 'usage: scripts/new-skill.sh <category> <name> "<description>"' >&2
  exit 1
fi

CATEGORY="$1"
NAME="$2"
DESC="$3"

if ! printf '%s' "$NAME" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
  echo "name must be lowercase words separated by '-'" >&2
  exit 1
fi

DIR="$REPO/skills/$CATEGORY/$NAME"
if [ -e "$DIR/SKILL.md" ]; then
  echo "already exists: $DIR/SKILL.md" >&2
  exit 1
fi

AUTHOR="${AUTHOR:-$(git -C "$REPO" config user.name 2>/dev/null || echo 'Agentic Repo')}"
mkdir -p "$DIR"

cat > "$DIR/SKILL.md" <<EOF
---
name: $NAME
description: "$DESC"
version: 0.1.0
author: $AUTHOR
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: []
    category: $CATEGORY
    related_skills: []
---

# ${NAME//-/ }

## When to Use

- Kondisi yang memicu skill ini.
- Kondisi yang BUKAN untuk skill ini.

## Procedure

1. Langkah pertama.
2. Langkah kedua.

## Pitfalls

- Kesalahan umum dan cara menghindarinya.

## Verification

- Cara membuktikan hasilnya benar.
EOF

echo "created: $DIR/SKILL.md"
echo "next: python3 scripts/validate.py"
