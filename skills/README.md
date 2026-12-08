# Skills

Prosedur yang dimuat on-demand oleh agent. Format mengikuti standar
[Agent Skills](https://agentskills.io/specification) sehingga bisa dibaca
Hermes, OpenCode, dan Claude Code.

## Layout

```
skills/
├── <kategori>/
│   └── <nama-skill>/
│       ├── SKILL.md          # wajib
│       ├── references/       # dokumen rujukan, dimuat saat perlu
│       ├── templates/        # format output
│       ├── scripts/          # helper yang bisa dipanggil skill
│       └── assets/           # file pendukung
└── README.md
```

Kategori yang dipakai saat ini: `docs`, `software-development`. Tambah kategori
baru hanya bila benar-benar berbeda domain.

## Frontmatter minimal

```yaml
---
name: my-skill
description: "Satu kalimat: kapan dipakai dan hasilnya apa."
version: 1.0.0
author: Nama Anda
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [tag1, tag2]
    category: docs
    related_skills: [other-skill]
---
```

Aturan:

- `name`: huruf kecil, `-`, maksimal 64 karakter, sama dengan nama direktori.
- `description`: maksimal 1024 karakter; ini yang dibaca model untuk memilih
  skill, jadi sebutkan *trigger*-nya.
- `metadata.hermes` boleh berisi field khusus Hermes; harness lain mengabaikannya.
- Jangan taruh rahasia di mana pun.

## Body yang baik

Urutan section yang dianjurkan:

```markdown
# Judul

## When to Use
Kondisi yang memicu skill ini, dan kondisi yang BUKAN untuk skill ini.

## Procedure
Langkah bernomor, dengan command/path yang benar-benar ada.

## Pitfalls
Kesalahan umum + penyebabnya + cara menghindari.

## Verification
Cara membuktikan hasilnya benar.
```

Detail berat (tabel panjang, contoh besar, provider quirk) taruh di
`references/` dan rujuk dari body. Body `SKILL.md` sebaiknya di bawah ~24k
karakter.

## Menambah skill

```bash
scripts/new-skill.sh <kategori> <nama> "Deskripsi singkat."
python3 scripts/validate.py
```

Panduan lengkap: `../docs/authoring-skills.md`.
