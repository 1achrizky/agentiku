# Panduan Pemakaian

Panduan operasional repo `agentic` / `agentiku`: cara memakai skill & agent,
menjalankan pipeline dokumen, menambah capability, dan merawat repo.

---

## 0. Status pemasangan saat ini

| Hal | Nilai |
|---|---|
| Repo | `~/agentic` |
| Remote | `git@github.com:1achrizky/agentiku.git` (SSH) |
| Skill Hermes | `skills.create_dir` → `~/agentic/skills` |
| OpenCode skills | `~/agentic/skills` + `~/.hermes/skills` |
| OpenCode instructions | `~/agentic/instructions/global.md` |
| OpenCode agents | `~/.config/opencode/agents/*.md` (symlink ke repo) |
| Backup skill lama | `~/.hermes/backups/skills-migrated-20261208/` |
| Backup config OpenCode | `~/.config/opencode/opencode.jsonc.bak.*` |

Cek kapan saja:

```bash
cd ~/agentic
scripts/link.sh --check
python3 scripts/validate.py
```

---

## 1. Konsep 60 detik

```
instructions/  → aturan main (berlaku lintas tugas)
skills/        → prosedur (cara mengerjakan)
agents/        → peran + kontrak serah-terima (siapa, kapan, ke siapa)
```

| Anda ingin... | Pakai |
|---|---|
| Mengubah gaya jawaban, bahasa, larangan | `instructions/` |
| Menambah kemampuan/langkah kerja baru | `skills/` |
| Membuat spesialis yang menyerahkan hasil ke spesialis lain | `agents/` |

Aturan emas: **agent tidak menyalin prosedur skill.** Agent memilih kapan
dipakai, menyiapkan input, lalu memanggil skill.

---

## 2. Pipeline dokumen

```
ticketing → project-docs → tech-docs → wi-builder → backend-implementor
   tiket        PRD/sprint     kontrak teknis   work item    implementasi BE
```

Contoh hasil akhir di sebuah proyek:

```
<Project>/
├── Tickets/TKT-1.md
├── README.md
└── MN1-Project-Overview/
    ├── README.md
    └── Sprints/Sprint_1/
        ├── README.md
        └── Technical/
            ├── UI_Flow.md
            ├── Data_Model.md
            ├── API_Contract.md
            └── Work_Items/
                ├── Backend.md
                ├── Frontend_Web.md
                └── Frontend_Mobile.md
```

Kontrak lengkap: `instructions/project-docs-workflow.md`.

---

## 3. Menjalankan pipeline

### 3a. Hermes (satu profile, delegasi berurutan)

Buka Hermes di root proyek tujuan, lalu panggil skill tahap pertama:

```bash
cd ~/taman
hermes
```

```text
/ticketing Buat tiket untuk: halaman laporan bulanan perlu filter per kelas dan export PDF.
```

Setelah tiket dibuat, lanjutkan tahap berikutnya secara alami:

```text
Lanjutkan pipeline dokumen untuk Tickets/TKT-1.md.
Gunakan agent project-docs, lalu tech-docs, lalu wi-builder.
Berhenti dan tanya saya jika ada informasi yang hilang.
```

Hermes akan memuat skill yang relevan dan memakai brief agent dari
`agents/*.md`. Tidak perlu membuat 4 profile; lihat
`docs/authoring-agents.md` untuk kapan perlu naik ke profile.

Jika ingin memaksa isolasi (model/memory/kredensial terpisah):

```bash
hermes profile create tech-docs
# isi SOUL.md profile dengan body agents/tech-docs.md
hermes -p tech-docs chat
```

### 3b. OpenCode

Agent sudah terdaftar sebagai `subagent`. Panggil dari sesi utama:

```bash
cd ~/taman
opencode
```

```text
Gunakan subagent ticketing untuk mengklasifikasikan issue ini dan tulis tiketnya:
halaman laporan bulanan perlu filter per kelas dan export PDF.
```

Lalu:

```text
Gunakan subagent project-docs, lanjutkan tech-docs, lalu wi-builder
untuk sprint yang baru dibuat. Ikuti instructions/project-docs-workflow.md.
```

Skill juga bisa dimuat langsung dengan meminta agent memakai skill bernama
tertentu (mis. "pakai skill tech-docs").

### 3c. Claude Code / Codex

- **Claude Code:** setelah `scripts/link.sh --claude`, agent tersedia sebagai
  subagent. Contoh: `Use the ticketing subagent to classify this issue: ...`
- **Codex:** tidak punya subagent/skill loader native. Rujuk
  `agents/<nama>.md` dan `skills/**/SKILL.md` dari `AGENTS.md`, atau tempel
  isinya ke prompt.

---

## 4. Memakai skill satuan

Skill bisa dipakai tanpa pipeline penuh.

| Kebutuhan | Skill |
|---|---|
| Menulis/memperbarui PRD & sprint | `project-docs` |
| Mendesain UI flow/data model/API | `tech-docs` |
| Memecah sprint jadi task | `wi-builder` |
| Membuat tiket | `ticketing` |
| Implementasi backend dari dokumen | `backend-from-spec` |
| Mengimplementasi WI backend satu sprint | agent `backend-implementor` (memakai `backend-from-spec`) |
| Mengimplementasi WI frontend satu sprint | agent `frontend-implementor` (memakai `frontend-from-spec`) |
| Mengimplementasi frontend dari dokumen spec | `frontend-from-spec` |
| Memasang CLI/service pihak ketiga | `cli-tool-install` |

Contoh Hermes:

```text
/project-docs Perbarui README menu MN2-Kanban-Board untuk fitur filter baru.
```

Contoh OpenCode:

```text
Pakai skill tech-docs untuk membuat Technical/ pada Sprint_1.
```

---

## 5. Menambah skill baru

```bash
cd ~/agentic
scripts/new-skill.sh <kategori> <nama> "Deskripsi singkat."
```

Lalu isi `skills/<kategori>/<nama>/SKILL.md`:

```markdown
## When to Use
- ...

## Procedure
1. ...

## Pitfalls
- ...

## Verification
- ...
```

Aturan:

- `name` = nama folder, huruf kecil, `-`.
- `description` = pemicu + hasil; ini yang dibaca model.
- Detail berat → `references/`.
- Field khusus Hermes hanya di `metadata.hermes`.

Validasi & commit:

```bash
python3 scripts/validate.py
git add -A
git commit -m "skills: tambah <nama>"
git push
```

Karena `skills.create_dir` mengarah ke repo, skill yang dibuat otomatis oleh
agent Hermes juga muncul di `git status`. Review dulu, baru commit.

---

## 6. Menambah agent baru

```bash
cd ~/agentic
scripts/new-agent.sh <nama> "Deskripsi singkat."
```

Isi minimal:

- `## Role` — apa yang dikerjakan dan tidak dikerjakan;
- `## Inputs` / `## Outputs`;
- `## Handoff` — field yang diteruskan;
- `## Skills` — skill yang dipanggil;
- `## Guardrails`.

Setelah itu pasang ulang ke OpenCode:

```bash
scripts/link.sh --opencode
opencode debug agents
```

---

## 7. Sinkronisasi & update

| Setelah mengubah... | Jalankan |
|---|---|
| Skill/agent | `python3 scripts/validate.py` lalu `scripts/link.sh` |
| Config OpenCode | `scripts/link.sh --opencode` |
| Hermes | `scripts/link.sh --hermes` |
| Semua harness | `scripts/link.sh --all` |
| Ingin melepas | `scripts/unlink.sh --all` |
| Cek status | `scripts/link.sh --check` |

**Hermes update:** `hermes update` hanya menyentuh skill bawaan. Tiga skill
custom yang dimigrasi tidak akan dikembalikan ke `~/.hermes/skills`, jadi repo
tetap sumbernya.

---

## 8. Git workflow

```bash
cd ~/agentic
git status
git add -A
git commit -m "<scope>: <ringkasan>"
git push
```

Scope yang dipakai: `skills`, `agents`, `instructions`, `adapters`, `scripts`,
`docs`.

### Autentikasi push

Repo ini memakai **SSH** dan key `~/.ssh/id_ed25519` sudah terautentikasi
sebagai `1achrizky`, jadi `git push` langsung bekerja.

Jika ingin memakai HTTPS (token), ubah remote dan siapkan Personal Access
Token:

```bash
git remote set-url origin https://github.com/1achrizky/agentiku.git
git config --global credential.helper store   # opsional
git push
# username: 1achrizky
# password: <personal access token>
```

Membuat token: GitHub → Settings → Developer settings → Personal access
tokens → Fine-grained tokens → izinkan `Contents: Read and write` untuk repo
`agentiku`.

Kembali ke SSH:

```bash
git remote set-url origin git@github.com:1achrizky/agentiku.git
```

Jika identitas git belum diatur:

```bash
git config --global user.name  "Nama Anda"
git config --global user.email "email@anda"
```

Repo ini sudah memakai identitas lokal `1achrizky`; ganti bila perlu dengan
`git config user.name ...` di dalam `~/agentic`.

---

## 9. Troubleshooting

| Gejala | Penyebab | Solusi |
|---|---|---|
| Skill tidak muncul di Hermes | `create_dir` belum di-set / sesi lama | `scripts/link.sh --hermes`, buka sesi/turn baru, `hermes skills list` |
| Skill repo tertutup versi lama | Salinan di `~/.hermes/skills` menang | Hapus salinan lokal; precedence: local > create_dir |
| OpenCode tidak melihat skill | Hanya `opencode.jsonc` dibaca | `scripts/link.sh --opencode`; cek `opencode debug config` |
| Agent `README` muncul di OpenCode | Folder agents di-symlink utuh | Sudah diperbaiki: link per-file; jalankan ulang `link.sh --opencode` |
| OpenCode config rusak | Edit manual | Pulihkan `~/.config/opencode/opencode.jsonc.bak.*` |
| Ingin mengembalikan skill migrasi | Butuh versi lama | Salin dari `~/.hermes/backups/skills-migrated-20261208/` |
| Validasi gagal | Frontmatter/nama/referensi | Baca pesan `ERROR`/`WARN` dari `validate.py` |

---

## 10. Checklist harian

- [ ] `python3 scripts/validate.py` sebelum commit.
- [ ] Tidak ada rahasia di file yang di-commit.
- [ ] Nama skill unik; tidak ada salinan di `~/.hermes/skills`.
- [ ] Agent merujuk skill, bukan menyalin prosedurnya.
- [ ] `scripts/link.sh --check` setelah mengubah config/harness.
- [ ] `git push` setelah commit.
