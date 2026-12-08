---
name: ticketing
description: "Klasifikasikan issue jadi tiket (New Project/Improvement/Bug) + handoff."
version: 1.0.0
author: Agentic Repo
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [ticketing, triage, issue, prd, handoff]
    category: docs
    related_skills: [project-docs]
---

# Ticketing

Ubah issue mentah menjadi tiket yang terklasifikasi dan siap dikerjakan.
Skill ini berhenti di tiket; PRD dan sprint adalah milik `project-docs`.

## When to Use

- Pengguna memberikan issue, permintaan fitur, laporan bug, atau catatan bebas
  yang perlu diubah menjadi tiket.
- Sebuah pipeline membutuhkan klasifikasi sebelum dokumen proyek dibuat.

Jangan pakai untuk menulis PRD, sprint, API contract, atau work item — serahkan
ke skill hilir.

## Procedure

1. **Normalisasi input.** Ringkas issue menjadi: masalah/tujuan, pengguna yang
   terdampak, hasil yang diharapkan, dan batasan. Tandai informasi yang hilang
   alih-alih mengarang.
2. **Cek duplikat.** Cari `Tickets/TKT-*.md` di root proyek. Jika sudah ada tiket
   untuk masalah yang sama, perbarui tiket itu.
3. **Klasifikasikan** memakai tabel di bawah.
4. **Tentukan ID.** Pakai `TKT-<n>` berikutnya (n = angka tertinggi + 1). Jika
   belum ada folder `Tickets/`, mulai dari `TKT-1`.
5. **Tulis tiket** ke `<project-root>/Tickets/TKT-<n>.md` memakai template.
6. **Serahkan ke `project-docs`** dengan kontrak handoff di bawah.

## Klasifikasi

| Kategori | Ciri | Aksi hilir |
|---|---|---|
| **New Project** | Belum ada proyek/README, atau lingkup proyek baru | `project-docs` membuat README proyek + menu + `Sprint_1` |
| **Improvement / New Feature** | Proyek sudah ada; menambah/mengubah perilaku | `project-docs` memperbarui README terkait + sprint baru |
| **Bug Fixing** | Perilaku menyimpang dari yang sudah ditentukan | `project-docs` memperbarui sprint yang ada |

Jika ragu antara Improvement dan Bug Fixing: pilih Improvement ketika ada
perubahan requirement, Bug Fixing ketika requirement tetap dan implementasi
salah.

## Template tiket

```markdown
# TKT-<n> — <Judul singkat>

- **Kategori:** New Project | Improvement | Bug Fixing
- **Prioritas:** Low | Medium | High | Critical
- **Modul/Menu:** <nama menu atau "baru">
- **Status:** Open

## Masalah / Tujuan
<ringkasan 2-4 kalimat>

## Pengguna Terdampak
<role: Admin Sekolah, Teacher, Student, ...>

## Hasil yang Diharapkan
- <hasil terukur 1>
- <hasil terukur 2>

## Batasan
- <batasan teknis/bisnis, atau "tidak ada">

## Informasi yang Hilang
- <pertanyaan yang harus dijawab sebelum implementasi, atau "tidak ada">

## Acceptance Criteria
- [ ] <kriteria yang bisa diverifikasi>
```

## Handoff ke `project-docs`

Sertakan:

- path tiket (`Tickets/TKT-<n>.md`);
- kategori;
- project root;
- menu/modul target (atau "baru");
- bahasa dokumen (default: bahasa tiket).

Jangan menyerahkan tiket tanpa acceptance criteria; jika belum ada, tulis
asumsi eksplisit di bagian "Informasi yang Hilang".

## Pitfalls

- **Mengarang requirement.** Jika input tidak menyebutkannya, catat sebagai
  informasi hilang.
- **Bug fixing diperlakukan sebagai fitur baru.** Itu membuat sprint ganda;
  periksa apakah requirement sudah ada.
- **ID bentrok.** Selalu pindai folder `Tickets/` sebelum menulis.

## Verification

- File tiket ada di `Tickets/TKT-<n>.md` dan tidak menimpa tiket lain.
- Kategori dan prioritas terisi.
- Acceptance criteria bisa diverifikasi.
- Handoff menyebut path, kategori, dan project root.
