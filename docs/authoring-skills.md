# Authoring Skills

## 1. Buat kerangka

```bash
scripts/new-skill.sh <kategori> <nama> "Deskripsi singkat."
```

Hasil: `skills/<kategori>/<nama>/SKILL.md`.

## 2. Frontmatter

```yaml
---
name: nama-skill
description: "Kapan dipakai + hasilnya, satu kalimat."
version: 1.0.0
author: Nama Anda
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [tag1, tag2]
    category: kategori
    related_skills: [skill-lain]
---
```

| Field | Wajib | Catatan |
|---|---|---|
| `name` | ya | lowercase, `-`, ≤64, sama dengan nama folder |
| `description` | ya | ≤1024; ini yang dibaca model untuk memilih skill |
| `version` | tidak | semver |
| `author` | tidak | orang/tim |
| `license` | tidak | default MIT |
| `platforms` | tidak | `linux`, `macos`, `windows`; kosong = semua |
| `metadata.hermes` | tidak | field khusus Hermes (tags, category, related_skills) |

Jangan menaruh field non-portabel di root frontmatter. Letakkan di
`metadata.hermes` agar harness lain mengabaikannya dengan aman.

## 3. Body

Urutan yang dianjurkan:

```markdown
# Judul

## When to Use
Pemicu, dan kondisi yang BUKAN untuk skill ini.

## Procedure
1. Langkah dengan command/path nyata.
2. ...

## Pitfalls
- Kesalahan umum + penyebab + cara menghindari.

## Verification
- Cara membuktikan hasilnya benar.
```

Aturan:

- Tulis **prosedur**, bukan log sesi. Tanpa tanggal, nomor PR, atau cerita.
- Setiap command harus bisa dijalankan; jangan mengarang flag.
- Jika langkah bergantung pada platform, tulis kondisinya.
- Body idealnya < ~24k karakter. Di atas itu, pindahkan detail ke `references/`.

## 4. File pendukung

```
<skill>/
├── SKILL.md
├── references/   # dokumen rujukan (dimuat saat perlu)
├── templates/    # format output
├── scripts/      # helper yang dipanggil skill
└── assets/       # file pendukung
```

Rujuk dari body dengan path relatif, mis. `` `references/api-template.md` ``.
`scripts/validate.py` memperingatkan jika file yang dirujuk tidak ada.

## 5. Deskripsi yang baik

Model memilih skill dari `description`. Sertakan:

- **trigger**: "Use when ...", "Saat pengguna meminta ...";
- **hasil**: apa yang dihasilkan;
- **batas**: apa yang bukan tugas skill ini (opsional, tapi membantu).

Contoh:

```yaml
description: "Buat Technical/: UI flow, data model, dan API contract per sprint."
```

## 6. Uji

1. `python3 scripts/validate.py` — frontmatter, nama, referensi.
2. Muat skill di harness: `/nama-skill` (Hermes) atau minta agent memakainya.
3. Jalankan satu tugas nyata; perbaiki langkah yang ambigu.
4. Pastikan output sesuai `## Verification` milik skill.

## Anti-pattern

- Skill yang isinya hanya tautan ke dokumen luar tanpa prosedur.
- Dua skill dengan trigger hampir sama (model akan ragu memilih).
- Menyalin isi `AGENTS.md` ke dalam skill.
- Menaruh kredensial atau path pribadi di contoh.
