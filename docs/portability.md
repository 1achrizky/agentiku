# Portability Matrix

Ringkasan apa yang didukung tiap harness dan bagaimana repo ini menjembatani.

## Skills

| Harness | Lokasi | Format | Catatan |
|---|---|---|---|
| Hermes | `~/.hermes/skills`, `skills.create_dir`, `skills.external_dirs` | `SKILL.md` + frontmatter | precedence: project → local → create_dir → external |
| OpenCode | array `skills` di `opencode.jsonc` | `SKILL.md` | hanya satu file config utama |
| Claude Code | `~/.claude/skills/<name>/SKILL.md` | `SKILL.md` | symlink direktori skill |
| Codex | — | tidak ada loader native | rujuk path skill dari `AGENTS.md` |

## Agents

| Harness | Lokasi | Frontmatter | Catatan |
|---|---|---|---|
| OpenCode | `~/.config/opencode/agents/*.md` | `description`, `mode`, `name` | `mode: subagent` untuk pipeline |
| Claude Code | `~/.claude/agents/*.md` | `name`, `description`, `tools`, `model` | `mode` diabaikan |
| Hermes | profile (`~/.hermes/profiles/<name>/`) | `SOUL.md` + `profile.yaml` | tidak ada file subagent |
| Codex | — | — | gunakan `AGENTS.md` |

## Instructions

| Harness | Mekanisme |
|---|---|
| Hermes | `AGENTS.md`/`.hermes.md` per proyek; `~/.hermes/SOUL.md` persona global |
| OpenCode | array `instructions` di `opencode.jsonc` |
| Claude Code | `CLAUDE.md` |
| Codex | `AGENTS.md` |

## Yang portabel

- `SKILL.md` + `references/`, `templates/`, `scripts/`, `assets/`.
- Frontmatter umum: `name`, `description`, `version`, `author`, `license`,
  `platforms`.
- Body agent (prompt peran) dan frontmatter `name`/`description`/`mode`.

## Yang tidak portabel

- `metadata.hermes.*` — hanya Hermes; aman diabaikan harness lain.
- `tools`/`permissions` dengan nama tool spesifik — berbeda antar harness.
- `mode` — OpenCode memakai, Claude mengabaikan.
- Mekanisme delegasi — `delegate_task` (Hermes), `subagent` tool (OpenCode),
  Task tool (Claude), berbeda.
- Skill loader native — Codex tidak punya.

## Strategi adapter

1. Format kanonik tetap netral (lihat `docs/authoring-*.md`).
2. `scripts/link.sh` membuat symlink/konfigurasi untuk harness yang terpasang.
3. Jangan mengubah format kanonik demi satu harness; tambahkan adapter.
4. Jika suatu harness butuh transformasi, tulis script kecil di `scripts/`,
   bukan salinan manual.

## Verifikasi cepat

```bash
# Hermes
hermes config get skills.create_dir
hermes skills list | grep -E 'ticketing|project-docs|tech-docs|wi-builder'

# OpenCode
opencode debug config
opencode debug agents

# Claude (jika terpasang)
ls ~/.claude/skills ~/.claude/agents

# Codex (jika terpasang)
cat ~/.codex/AGENTS.md
```
