# Arsitektur

## Tujuan

Membuat satu set capability yang:

- **portabel** — dipakai Hermes, OpenCode, Claude Code, Codex dari sumber yang sama;
- **maintainable** — perubahan lewat git, tervalidasi, dan bisa di-rollback;
- **scalable** — menambah skill/agent baru tanpa menduplikasi logika atau
  membuat bentrok nama.

## Tiga lapisan

```
instructions/   aturan perilaku (lintas tugas)
skills/         prosedur (cara mengerjakan)
agents/         peran + kontrak serah-terima (siapa, kapan, ke siapa)
```

Pemisahan ini mencegah tiga masalah umum:

1. **Aturan tercampur prosedur** — agent mengulang aturan di setiap tugas.
2. **Prosedur terduplikasi** — agent A dan B punya salinan langkah yang berbeda.
3. **Konflik nama** — satu nama dipakai untuk arti yang berbeda tanpa batas
   yang jelas.

## Source of truth & precedence

Repo ini adalah sumber untuk skill milik Anda. Hermes dan OpenCode membaca
langsung dari sini; tidak ada salinan.

Urutan precedence skill di Hermes:

```
project → local (~/.hermes/skills) → skills.create_dir → external_dirs
```

Konsekuensi:

- `skills.create_dir` diarahkan ke `~/agentic/skills`.
- Skill custom yang juga ada di `~/.hermes/skills` **harus dihapus** dari sana,
  karena local menang dan akan menutupi versi repo. Tiga skill custom sudah
  dipindahkan.
- Skill bawaan Hermes tetap di `~/.hermes/skills`; tidak dimigrasi agar tidak
  bentrok dengan `hermes update`.

## Namespace nama

| Hal | Namespace | Boleh sama? |
|---|---|---|
| Skill `project-docs` | `skills/docs/project-docs/` | Ya, dengan agent `project-docs` |
| Agent `project-docs` | `agents/project-docs.md` | Ya, selama agent hanya merujuk skill |
| Instruction | `instructions/` | Tidak memakai nama skill |

Nama yang sama **bukan** konflik teknis karena direktori berbeda, tetapi harus
konsisten artinya: agent = peran, skill = prosedur. Jika agent butuh perilaku
berbeda dari skill bernama sama, ganti nama agent (mis. `docs-editor`) agar
tidak menyesatkan.

## Pipeline dokumen

```
ticketing → project-docs → tech-docs → wi-builder
   tiket        PRD/sprint     kontrak teknis   work item
```

Setiap tahap:

- punya input dan output file yang eksplisit;
- memuat satu skill untuk langkah detail;
- menyerahkan path + metadata ke tahap berikutnya (`instructions/project-docs-workflow.md`).

## Skala

- **Tambah skill**: kategori baru hanya jika domain benar-benar berbeda. Isi
  detail di `references/` agar `SKILL.md` tetap ringkas.
- **Tambah agent**: satu agent = satu output. Jika dua agent punya output sama,
  itu tanda harus digabung.
- **Tambah harness**: buat `adapters/<harness>/README.md` + dukungan di
  `scripts/link.sh`. Jangan ubah format kanonik demi satu harness.
- **Skill bawaan Hermes**: biarkan di `~/.hermes/skills`. Jika suatu saat ingin
  dimigrasi, lakukan per-skill dengan manifest origin agar update upstream tetap
  bisa dilacak (lihat `docs/roadmap.md`).

## Batasan yang disengaja

- Tidak ada build step. File Markdown adalah produk akhir.
- Tidak ada dependency runtime selain Python + PyYAML untuk validasi.
- Tidak ada rahasia di repo.
