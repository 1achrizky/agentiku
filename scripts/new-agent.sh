#!/usr/bin/env bash
# Scaffold a new agent. Usage: scripts/new-agent.sh <name> "description"
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ $# -lt 2 ]; then
  echo 'usage: scripts/new-agent.sh <name> "<description>"' >&2
  exit 1
fi

NAME="$1"
DESC="$2"

if ! printf '%s' "$NAME" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
  echo "name must be lowercase words separated by '-'" >&2
  exit 1
fi

FILE="$REPO/agents/$NAME.md"
if [ -e "$FILE" ]; then
  echo "already exists: $FILE" >&2
  exit 1
fi

cat > "$FILE" <<EOF
---
name: $NAME
description: "$DESC"
mode: subagent
---

# ${NAME//-/ } Agent

## Role

Satu paragraf: agent ini mengerjakan apa dan tidak mengerjakan apa.

## When invoked

- Kondisi yang memicu agent ini.

## Inputs

- Input yang wajib ada sebelum mulai.

## Outputs

- File/direktori yang dihasilkan.

## Procedure

1. Muat skill \`<skill-name>\`.
2. Ikuti prosedur skill; jangan menyalin langkahnya ke sini.
3. Serahkan output sesuai kontrak di bawah.

## Handoff

\`\`\`
field: <nilai>
\`\`\`

## Skills

- \`<skill-name>\` — untuk langkah detail.

## Guardrails

- Batasan yang tidak boleh dilanggar.
EOF

echo "created: $FILE"
echo "next: python3 scripts/validate.py"
