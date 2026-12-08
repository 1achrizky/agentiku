# Claude Code Adapter

`link.sh --claude` memasang symlink tanpa menyalin file:

```
~/.claude/skills/<name>      -> ~/agentic/skills/<category>/<name>
~/.claude/agents/<name>.md   -> ~/agentic/agents/<name>.md
```

Gunakan `CLAUDE_CONFIG_DIR` jika direktori config berbeda.

## Skills

Claude Code membaca `SKILL.md` dengan frontmatter `name` + `description`. Field
tambahan diabaikan. Karena itu skill repo langsung kompatibel.

## Agents

Frontmatter yang dipakai Claude Code:

```yaml
---
name: ticketing
description: "..."
# tools: Read, Write, Edit, Bash, Grep, Glob   # opsional
# model: inherit | sonnet | opus | haiku        # opsional
---
```

Format kanonik repo sudah memenuhi `name` + `description`. Field `mode`
diabaikan Claude, jadi aman.

Jika ingin membatasi tool, tambahkan `tools` **hanya** di salinan adapter,
karena nama tool berbeda dari OpenCode/Hermes.

## Instructions

- Global: `~/.claude/CLAUDE.md`
- Per proyek: `CLAUDE.md` di root proyek

`link.sh` tidak menimpa `CLAUDE.md`. Gabungkan manual:

```bash
cat ~/agentic/instructions/global.md >> ~/.claude/CLAUDE.md
```

## Verifikasi

```bash
ls -l ~/.claude/skills ~/.claude/agents
```

## Catatan

- Claude Code dan Hermes sama-sama membaca `CLAUDE.md`/`AGENTS.md`; hindari
  aturan yang saling bertentangan.
- Jika Claude tidak terpasang, `~/.claude` tetap bisa dibuat; tidak berbahaya.
