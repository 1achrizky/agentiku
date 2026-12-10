# Agents

Definisi peran yang bisa dijalankan sebagai subagent (OpenCode/Claude) atau
sebagai brief delegasi/profile (Hermes). Agent **tidak** memuat prosedur detail;
prosedur ada di `skills/`.

## Format kanonik

Satu file Markdown per agent di `agents/<nama>.md`:

```markdown
---
name: my-agent
description: "Kapan agent ini dipakai dan hasil akhirnya apa."
mode: subagent
---

# My Agent

## Role
...

## Inputs
...

## Outputs
...

## Handoff
...

## Skills
- `skill-name` — untuk langkah detail ...
```

Frontmatter ini kompatibel dengan OpenCode (`description`, `mode`) dan Claude
Code (`name`, `description`). Field `mode` diabaikan Claude; field `name`
dipakai OpenCode untuk menimpa ID dari nama file.

Nilai `mode`:

| Nilai | Arti |
|---|---|
| `subagent` | Hanya dipanggil oleh agent lain (default untuk pipeline ini) |
| `primary` | Bisa jadi agent utama sebuah sesi |
| `all` | Keduanya |

## Aturan penting

1. **Agent = siapa/kapan/serah-terima. Skill = bagaimana.** Jangan salin langkah
   skill ke body agent.
2. **Satu agent, satu output yang jelas.** Sebutkan file/direktori yang harus
   dihasilkan.
3. **Kontrak handoff eksplisit.** Siapa menerima apa, dalam bentuk apa.
4. **Nama boleh sama dengan skill** karena namespace berbeda (`agents/` vs
   `skills/`), tetapi agent wajib merujuk skill tersebut alih-alih
   menduplikasinya.

## Pipeline saat ini

```
ticketing → project-docs → tech-docs → wi-builder → backend-implementor
                                                   └→ frontend-implementor
```

Lihat `instructions/project-docs-workflow.md` untuk struktur direktori dan
template output.
