#!/usr/bin/env python3
"""Merge this repo's skills/instructions into an OpenCode config.

OpenCode reads a single main config file (opencode.jsonc), so we update it in
place. The previous file is backed up next to it before writing.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import sys
import time
from pathlib import Path


def strip_jsonc(text: str) -> str:
    out: list[str] = []
    i = 0
    n = len(text)
    in_string = False
    escaped = False
    while i < n:
        ch = text[i]
        if in_string:
            out.append(ch)
            if escaped:
                escaped = False
            elif ch == "\\":
                escaped = True
            elif ch == '"':
                in_string = False
            i += 1
            continue
        if ch == '"':
            in_string = True
            out.append(ch)
            i += 1
            continue
        if text.startswith("//", i):
            nl = text.find("\n", i)
            i = n if nl < 0 else nl
            continue
        if text.startswith("/*", i):
            end = text.find("*/", i + 2)
            i = n if end < 0 else end + 2
            continue
        out.append(ch)
        i += 1
    cleaned = "".join(out)
    return re.sub(r",(\s*[}\]])", r"\1", cleaned)


def main() -> int:
    repo = Path(sys.argv[1] if len(sys.argv) > 1 else ".").expanduser().resolve()
    default_cfg = (
        Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config"))
        / "opencode"
        / "opencode.jsonc"
    )
    cfg = Path(sys.argv[2]).expanduser() if len(sys.argv) > 2 else default_cfg

    data: dict = {}
    if cfg.exists():
        try:
            data = json.loads(strip_jsonc(cfg.read_text(encoding="utf-8"))) or {}
        except Exception as exc:
            print(f"cannot parse {cfg}: {exc}", file=sys.stderr)
            print("fix the file (or restore a .bak) and re-run.", file=sys.stderr)
            return 2
        if not isinstance(data, dict):
            print(f"{cfg} is not a JSON object", file=sys.stderr)
            return 2

    wanted = [str(repo / "skills")]
    hermes_skills = Path.home() / ".hermes" / "skills"
    if hermes_skills.is_dir():
        wanted.append(str(hermes_skills))

    current = data.get("skills")
    urls: list[str] = []
    existing: list[str] = []
    if isinstance(current, dict):
        existing = [str(p) for p in current.get("paths", [])]
        urls = [str(u) for u in current.get("urls", [])]
    elif isinstance(current, list):
        existing = [str(p) for p in current]

    merged: list[str] = []
    for path in wanted + existing:
        if path not in merged:
            merged.append(path)

    if urls:
        data["skills"] = {"paths": merged, "urls": urls}
    else:
        data["skills"] = merged

    instructions = data.get("instructions") or []
    if not isinstance(instructions, list):
        instructions = [str(instructions)]
    global_md = str(repo / "instructions" / "global.md")
    if global_md not in instructions:
        instructions.append(global_md)
    data["instructions"] = instructions

    data.setdefault("$schema", "https://opencode.ai/config.json")

    if cfg.exists():
        stamp = time.strftime("%Y%m%d-%H%M%S")
        backup = cfg.with_name(cfg.name + f".bak.{stamp}")
        shutil.copy2(cfg, backup)
        print(f"backup: {backup}")

    cfg.parent.mkdir(parents=True, exist_ok=True)
    header = (
        "// Partly managed by ~/agentic/scripts/link.sh.\n"
        "// The repo is the source of truth; edit skills there, then re-run link.sh.\n"
    )
    cfg.write_text(
        header + json.dumps(data, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"updated: {cfg}")
    print(f"  skills: {merged}")
    print(f"  instructions: {instructions}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
