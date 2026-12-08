---
name: wi-builder
description: "Pecah Technical docs jadi Work_Items Backend, Web, dan Mobile."
version: 1.0.0
author: Agentic Repo
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [work-items, backlog, sprint, acceptance-criteria, api]
    category: docs
    related_skills: [tech-docs]
---

# WI Builder

Ubah kontrak teknis menjadi work item yang bisa dikerjakan per platform.
Output selalu tiga file di `<Sprint>/Technical/Work_Items/`:
`Backend.md`, `Frontend_Web.md`, `Frontend_Mobile.md`.

## When to Use

- `tech-docs` sudah menghasilkan `UI_Flow.md`, `Data_Model.md`, dan
  `API_Contract.md`.
- Sebuah sprint perlu dipecah menjadi task implementasi dengan status dan
  acceptance criteria.

Jangan pakai untuk mendesain API/data model (itu `tech-docs`) atau menulis kode.

## Inputs

- `<Sprint>/Technical/API_Contract.md`
- `<Sprint>/Technical/Data_Model.md`
- `<Sprint>/Technical/UI_Flow.md`
- `<Sprint>/README.md` dan tiket sumber

## Procedure

1. **Petakan sumber ke work item.** Setiap endpoint → minimal satu item
   Backend. Setiap alur UI → item Web/Mobile sesuai target platform.
2. **Beri ID.** `WI-BE-<n>` (backend), `WI-FEW-<n>` (frontend web),
   `WI-FEM-<n>` (frontend mobile). Mulai dari 1 per file.
3. **Tulis ringkasan** (tabel) lalu detail per item.
4. **Hubungkan dependensi.** Item frontend mencantumkan endpoint yang
   dibutuhkan; item backend mencantumkan entitas/data model terkait.
5. **Tulis acceptance criteria** yang bisa diverifikasi (bukan "berfungsi
   dengan baik").
6. **Cek cakupan.** Tidak ada endpoint tanpa item; tidak ada item tanpa
   rujukan endpoint/alur.

## Template `Backend.md` / `Frontend_Web.md` / `Frontend_Mobile.md`

```markdown
# Work Items — <Platform> — Sprint <n>

## Summary

| ID | Title | Related API | Status |
|---|---|---|---|
| WI-BE-1 | <judul> | `POST /api/v1/<resource>` | TODO |

## Detail

### WI-BE-1 — <Judul>

- **Status:** TODO | PROGRESS | REVIEW | DONE
- **Related API:** `POST /api/v1/<resource>`
- **Depends on:** <ID lain, atau "-">
- **Description:** <apa yang dibangun dan mengapa>
- **Acceptance Criteria:**
  - [ ] <kriteria terukur>
  - [ ] <kriteria terukur>
```

## Panduan pemecahan

| Sumber | Backend | Frontend Web | Frontend Mobile |
|---|---|---|---|
| Endpoint baru | handler, validasi, auth, test | panggil endpoint + state | panggil endpoint + state |
| Perubahan endpoint | migrasi + kompatibilitas | sesuaikan payload | sesuaikan payload |
| Alur UI baru | endpoint pendukung | halaman + komponen | layar + navigasi |
| Bug fixing | perbaikan + regression test | perbaikan state/render | perbaikan state/render |

Jika platform tidak ada di proyek (mis. tanpa mobile), tetap buat file dengan
satu baris "Tidak ada work item untuk platform ini" agar struktur konsisten.

## Pitfalls

- **Item terlalu besar.** Pecah sampai bisa selesai dalam satu sesi kerja.
- **Acceptance criteria kabur.** Harus bisa dibuktikan (status code, field,
  perilaku layar).
- **Dependensi tidak dicatat.** Frontend yang menunggu endpoint harus
  menyebutkannya.
- **Status awal bukan TODO.** Jangan menandai DONE tanpa bukti.

## Verification

- Tiga file ada di `<Sprint>/Technical/Work_Items/`.
- ID unik dan berurutan per platform.
- Setiap item punya Related API (kecuali item murni UI) dan acceptance criteria.
- Setiap endpoint di `API_Contract.md` punya minimal satu item Backend.
