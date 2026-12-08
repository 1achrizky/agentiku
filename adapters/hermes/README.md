# Hermes Adapter

## Skills

Arahkan Hermes untuk membaca skill langsung dari repo:

```bash
hermes config set skills.create_dir /home/ubuntu/agentic/skills
```

Efek:

- Skill baru yang dibuat agent Hermes mendarat di `~/agentic/skills`.
- Repo ikut ter-scan di `skills_list`, `skill_view`, dan `/nama-skill`.

Alternatif read-only (tanpa menulis balik ke repo):

```bash
hermes config set skills.external_dirs '["/home/ubuntu/agentic/skills"]'
```

Precedence: `project → local (~/.hermes/skills) → create_dir → external_dirs`.
Karena itu, **jangan** menyimpan salinan skill yang sama di
`~/.hermes/skills`; salinan lokal akan menutupi versi repo.

Verifikasi:

```bash
hermes config get skills.create_dir
hermes skills list
```

## Instructions

- **Per proyek:** `AGENTS.md` atau `.hermes.md` di root repo proyek. Ini cara
  yang dianjurkan untuk aturan pipeline.
- **Global persona:** `~/.hermes/SOUL.md`. Jangan ditimpa otomatis oleh
  `link.sh`; gabungkan manual jika perlu.
- `instructions/global.md` bisa dijadikan isi `AGENTS.md` proyek.

## Agents

Hermes tidak memakai file subagent. Dua opsi:

1. **Satu profile + delegasi (default).** Gunakan body `agents/*.md` sebagai
   brief `delegate_task`. Skill dipakai untuk prosedur.
2. **Profile per agent.** Untuk isolasi model/memory/kredensial:

   ```bash
   hermes profile create tech-docs
   # isi SOUL.md profile dengan body agents/tech-docs.md
   hermes -p tech-docs chat
   ```

Lihat `docs/authoring-agents.md` untuk kriteria memilih.

## Catatan

- `link.sh --hermes` hanya mengatur `skills.create_dir`; tidak menyentuh
  `SOUL.md` atau config lain.
- `unlink.sh --hermes` menghapus `skills.create_dir` (tidak menghapus file).
