# AGENTS.md — aturan kerja di repo `agentic`

File ini dibaca otomatis oleh Hermes, OpenCode, dan Codex saat bekerja di repo ini.

## Tujuan repo

`agentic` adalah source-of-truth untuk skills, agents, dan instructions yang
dipakai lintas harness. Perubahan di sini memengaruhi semua harness, jadi
perlakukan seperti kode produksi.

## Aturan wajib

1. **Jangan menyalin skill ke `~/.hermes/skills`.** Repo ini sumbernya. Hermes
   membaca lewat `skills.create_dir`; OpenCode lewat array `skills`.
2. **Satu skill = satu direktori** berisi `SKILL.md`. Nama direktori = `name` di
   frontmatter, huruf kecil, dipisah tanda hubung.
3. **Prosedur hanya di skill.** Agent tidak boleh menduplikasi langkah detail;
   agent hanya memilih kapan dipakai dan kontrak serah-terimanya.
4. **Field portabel di root frontmatter** (`name`, `description`, `version`,
   `author`, `license`, `platforms`). Field khusus Hermes hanya di
   `metadata.hermes`.
5. **Rahasia tidak boleh masuk repo.** Tidak ada API key, token, atau path
   kredensial di file mana pun.
6. **Validasi sebelum commit:**

   ```bash
   python3 scripts/validate.py
   ```

7. **Jangan hapus pekerjaan pengguna.** File yang tidak Anda buat dan tidak
   terkait perubahan ini dibiarkan apa adanya.

## Gaya penulisan

- Skill dan agent ditulis dalam bahasa Inggris agar portabel; **output dokumen
  mengikuti bahasa tiket** (tiket Indonesia → dokumen Indonesia).
- Ringkas dan dapat dieksekusi. Hindari narasi insiden, nomor PR, atau tanggal.
- Setiap klaim operasional harus bisa diverifikasi (command, path, atau tool).

## Struktur commit

```
<scope>: <ringkasan singkat>

scope: skills | agents | instructions | adapters | scripts | docs
```

Contoh: `skills: tambah fallback saat gh tidak terpasang`.
