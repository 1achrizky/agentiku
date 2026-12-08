#!/usr/bin/env python3
"""Validate skills and agents in this repo.

Exit code 0 = no errors (warnings allowed), 1 = errors found.
Requires PyYAML (installed with Hermes).
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
REF_RE = re.compile(
    r"(?:references|templates|scripts|assets|examples)/"
    r"[A-Za-z0-9._/-]+\.(?:md|py|sh|js|mjs|json|ya?ml|html)"
)
AGENT_MODES = {"primary", "subagent", "all"}

errors: list[str] = []
warnings: list[str] = []


def rel(path: Path) -> str:
    return str(path.relative_to(ROOT))


def split_frontmatter(text: str):
    if not text.startswith("---"):
        return None, text
    match = re.match(r"^---\r?\n(.*?)\r?\n---\r?\n?(.*)$", text, re.S)
    if not match:
        return None, text
    raw = match.group(1)
    body = match.group(2)
    try:
        data = yaml.safe_load(raw) or {}
    except yaml.YAMLError as exc:  # pragma: no cover - defensive
        return exc, body
    return data, body


def check_common(data, path: Path, kind: str) -> str | None:
    if data is None:
        errors.append(f"{rel(path)}: missing YAML frontmatter")
        return None
    if isinstance(data, Exception):
        errors.append(f"{rel(path)}: invalid YAML frontmatter: {data}")
        return None
    if not isinstance(data, dict):
        errors.append(f"{rel(path)}: frontmatter must be a mapping")
        return None

    name = data.get("name")
    desc = data.get("description")

    if not name or not isinstance(name, str):
        errors.append(f"{rel(path)}: missing string 'name'")
    else:
        if not NAME_RE.match(name):
            errors.append(
                f"{rel(path)}: name '{name}' must be lowercase words separated by '-'"
            )
        if len(name) > 64:
            errors.append(f"{rel(path)}: name longer than 64 characters")

    if not desc or not isinstance(desc, str):
        errors.append(f"{rel(path)}: missing string 'description'")
    elif len(desc) > 1024:
        errors.append(f"{rel(path)}: description longer than 1024 characters")
    elif len(desc) > 160:
        warnings.append(
            f"{rel(path)}: description is {len(desc)} chars; keep it tight (<=160)"
        )

    if kind == "skill":
        if path.parent.name != name:
            warnings.append(
                f"{rel(path)}: name '{name}' differs from directory '{path.parent.name}'"
            )
    return name if isinstance(name, str) else None


def check_skill(path: Path) -> str | None:
    text = path.read_text(encoding="utf-8")
    data, body = split_frontmatter(text)
    name = check_common(data, path, "skill")
    if not isinstance(data, dict):
        return name

    if len(body) > 24000:
        warnings.append(
            f"{rel(path)}: body is {len(body)} chars; move detail to references/"
        )
    if "## When to Use" not in body:
        warnings.append(f"{rel(path)}: missing '## When to Use' section")

    for ref in sorted(set(REF_RE.findall(body))):
        if not (path.parent / ref).exists():
            warnings.append(f"{rel(path)}: referenced file not found: {ref}")
    return name


def check_agent(path: Path) -> str | None:
    text = path.read_text(encoding="utf-8")
    data, _ = split_frontmatter(text)
    name = check_common(data, path, "agent")
    if not isinstance(data, dict):
        return name

    mode = data.get("mode")
    if mode is None:
        warnings.append(f"{rel(path)}: missing 'mode' (defaults to primary)")
    elif mode not in AGENT_MODES:
        errors.append(
            f"{rel(path)}: mode '{mode}' must be one of {sorted(AGENT_MODES)}"
        )

    if name and path.stem != name:
        warnings.append(
            f"{rel(path)}: filename '{path.stem}' differs from name '{name}'"
        )
    return name


def main() -> int:
    skill_files = sorted(ROOT.glob("skills/**/SKILL.md"))
    agent_files = sorted(
        p for p in ROOT.glob("agents/*.md") if p.name.lower() != "readme.md"
    )

    print(f"repo: {ROOT}")
    print(f"skills: {len(skill_files)}  agents: {len(agent_files)}")

    seen: dict[str, list[Path]] = {}
    for path in skill_files:
        name = check_skill(path)
        if name:
            seen.setdefault(name, []).append(path)

    for name, paths in sorted(seen.items()):
        if len(paths) > 1:
            listed = ", ".join(rel(p) for p in paths)
            errors.append(f"duplicate skill name '{name}': {listed}")

    for path in agent_files:
        check_agent(path)

    for message in warnings:
        print(f"WARN  {message}")
    for message in errors:
        print(f"ERROR {message}")

    if errors:
        print(f"\nFAILED: {len(errors)} error(s), {len(warnings)} warning(s)")
        return 1
    print(f"\nOK: {len(warnings)} warning(s), 0 errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
