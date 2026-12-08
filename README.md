# Agentic

Satu source-of-truth untuk **skills**, **agents**, dan **instructions** yang dipakai
lintas harness AI: Hermes, OpenCode, Claude Code, dan Codex.

Repo ini sengaja menyimpan isi (bukan symlink ke `~/.hermes`), supaya:

- bisa di-review lewat git, punya riwayat perubahan, dan bisa di-rollback;
- bisa dipakai harness mana pun tanpa menduplikasi logika;
- skill baru yang dibuat agent Hermes langsung mendarat di sini
  (`skills.create_dir` diarahkan ke `skills/`).

## Struktur

```
agentic/
├── skills/          # prosedur (format Agent Skills: SKILL.md + frontmatter)
├── agents/          # persona + kontrak orkestrasi (Markdown + frontmatter)
├── instructions/    # aturan global & konvensi lintas-agent
├── adapters/        # cara memasang repo ini ke tiap harness
├── scripts/         # validate, scaffold, link/unlink
├── docs/            # arsitektur, panduan authoring, portability
├── AGENTS.md        # aturan kerja DI repo ini (dibaca Hermes/OpenCode/Codex)
└── README.md
```

## Tiga lapisan yang berbeda

| Lapisan | Menjawab | Tempat | Contoh |
|---|---|---|---|
| **Instruction** | "Aturan mainnya apa?" | `instructions/` | bahasa jawaban, larangan mengarang command |
| **Skill** | "Caranya bagaimana?" | `skills/` | `project-docs`: cara menyusun README/PRD + sprint |
| **Agent** | "Siapa yang mengerjakan, kapan, dan serah-terima ke siapa?" | `agents/` | `ticketing` → `project-docs` → `tech-docs` → `wi-builder` |

Aturan penting: **agent tidak boleh menduplikasi prosedur skill.** Agent memilih
kapan dipakai, menyiapkan input, lalu memanggil skill untuk langkah detail.

## Panduan

Panduan pemakaian lengkap (pipeline, per-harness, git, troubleshooting):
**[`docs/usage.md`](docs/usage.md)**.

## Quick start

```bash
cd ~/agentic

# validasi semua SKILL.md & agent
python3 scripts/validate.py

# buat skill baru
scripts/new-skill.sh docs my-skill "Deskripsi singkat."

# buat agent baru
scripts/new-agent.sh my-agent "Deskripsi singkat."

# pasang ke harness yang terpasang (Hermes + OpenCode)
scripts/link.sh

# lihat status wiring tanpa mengubah apa pun
scripts/link.sh --check
```

## Memasang ke harness

| Harness | Skills | Agents | Instructions |
|---|---|---|---|
| Hermes | `skills.create_dir` → `skills/` | profile (opsional) | `AGENTS.md` / `SOUL.md` |
| OpenCode | `skills` path di `opencode.jsonc` | `~/.config/opencode/agents/` | `instructions` |
| Claude Code | `~/.claude/skills/<name>` | `~/.claude/agents/<name>.md` | `CLAUDE.md` |
| Codex | tidak ada loader native; rujuk lewat prompt | `AGENTS.md` | `AGENTS.md` |

Detail per harness ada di `adapters/<harness>/README.md`.

## Menambah skill

1. `scripts/new-skill.sh <kategori> <nama> "<deskripsi>"`
2. Isi `SKILL.md`: `## When to Use`, `## Procedure`, `## Pitfalls`, `## Verification`.
3. Taruh file pendukung di `references/`, `templates/`, `scripts/`, atau `assets/`.
4. `python3 scripts/validate.py`
5. Commit.

Panduan lengkap: `docs/authoring-skills.md`.

## Menambah agent

1. `scripts/new-agent.sh <nama> "<deskripsi>"`
2. Isi peran, input, output, kontrak serah-terima, dan skill yang dipanggil.
3. Jangan tulis ulang prosedur skill di body agent.
4. `python3 scripts/validate.py`

Panduan lengkap: `docs/authoring-agents.md`.

## Prinsip maintainability

- **Satu nama, satu tempat.** Nama skill unik; tidak ada salinan di `~/.hermes/skills`.
- **Frontmatter portabel.** Field umum di root; field khusus Hermes hanya di
  `metadata.hermes`.
- **File kecil.** `SKILL.md` ringkas; detail berat masuk `references/`.
- **Validasi di CI.** Setiap push menjalankan `scripts/validate.py`.
- **Jangan commit rahasia.** API key tetap di `.env` masing-masing harness.

## Status migrasi

Repo memuat:

- **3 skill yang dimigrasi** dari `~/.hermes/skills`:
  - `docs/project-docs`
  - `software-development/backend-from-spec`
  - `software-development/cli-tool-install`
- **3 skill pipeline baru**: `docs/ticketing`, `docs/tech-docs`,
  `docs/wi-builder`.
- **4 agent**: `ticketing`, `project-docs`, `tech-docs`, `wi-builder`.

Skill bawaan Hermes lainnya (44 buah) **tidak** dipindahkan untuk menghindari
bentrok; skill itu tetap dikelola `hermes update` di `~/.hermes/skills/` dan
tetap bisa dibaca OpenCode lewat path kedua. Lihat `docs/roadmap.md`.

Remote: `git@github.com:1achrizky/agentiku.git` (SSH).
