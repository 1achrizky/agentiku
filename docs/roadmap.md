# Roadmap

## Sudah

- [x] Repo source-of-truth di `~/agentic`.
- [x] Migrasi 3 skill custom (`project-docs`, `backend-from-spec`,
      `cli-tool-install`).
- [x] Pipeline skill + agent: `ticketing → project-docs → tech-docs → wi-builder`.
- [x] Validator + CI.
- [x] Script `link.sh` / `unlink.sh` untuk Hermes, OpenCode, Claude, Codex.

## Berikutnya

### 1. Push ke remote

Belum ada `gh` CLI dan identitas git global. Setelah tersedia:

```bash
git config user.name  "Nama Anda"
git config user.email "email@anda"
git remote add origin git@github.com:<akun>/agentic.git
git push -u origin main
```

### 2. Evaluasi skill bawaan Hermes

44 skill bawaan sengaja tidak dimigrasi. Jika ingin sebagian jadi portabel:

- pilih per-skill, jangan semuanya;
- catat origin + versi upstream di `manifest.yaml` (belum ada);
- sediakan `scripts/harvest-hermes.sh` untuk menarik ulang dari
  `~/.hermes/skills` atau repo upstream;
- pastikan tidak ada nama yang bentrok dengan skill custom.

### 3. Skill bundle

Kelompokkan pipeline menjadi satu perintah:

```
/sprint-docs  → ticketing + project-docs + tech-docs + wi-builder
```

Hermes mendukung `~/.hermes/skill-bundles/*.yaml`; OpenCode/Claude memakai
instruksi biasa. Tambahkan adapter bundle bila diperlukan.

### 4. Contoh proyek

Buat `examples/` berisi satu proyek kecil yang menjalankan pipeline end-to-end,
sehingga perubahan skill bisa diuji terhadap output nyata.

### 5. Test

- Validator saat ini mengecek struktur. Tambahkan test yang menjalankan
  pipeline pada fixture dan memeriksa keberadaan file output.
- Pertimbangkan `pre-commit` hook yang memanggil `scripts/validate.py`.

### 6. Agent tambahan

Kandidat setelah pipeline stabil:

- `docs-reviewer` — memeriksa konsistensi lintas dokumen.
- `implementer` — mengerjakan `Work_Items` (lihat skill `backend-from-spec`).
- `qa` — memverifikasi acceptance criteria.

## Keputusan yang ditunda

- Migrasi massal skill bawaan: **tidak** sampai ada kebutuhan nyata.
- Profile Hermes per agent: **belum**, karena pipeline berurutan cukup dengan
  satu profile + delegasi. Naikkan ke profile hanya jika butuh isolasi
  model/memory/kredensial.
