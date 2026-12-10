---
name: frontend-from-spec
description: "Use when spec docs call for a frontend; build UI from UI_Flow/API_Contract, test, commit."
version: 0.1.0
author: Agentic Repo
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [frontend, ui, implementation, specification, svelte, sveltekit, tailwind, tanstack]
    category: software-development
    related_skills: [backend-from-spec, tech-docs, wi-builder]
---

# Frontend From Spec

Bangun frontend yang kebutuhannya hidup di dokumen proyek: README, sprint
docs, UI_Flow, API_Contract, dan Work_Items frontend. Hasil akhirnya berupa
halaman yang berjalan, terverifikasi, dan ter-commit — bukan rencana, stub,
atau deskripsi.

Aturan main: `instructions/frontend-convention.instruction.md` (struktur
folder, component usage, naming, styling, a11y). Baca sebelum membuat file.

## When to Use

- Repo berisi dokumen requirements (UI_Flow, API_Contract, Work_Items) dan
  pengguna meminta frontend dibangun dari dokumen itu.
- Permintaan menyebut stack, meminta halaman/fitur tertentu dari sprint, atau
  meminta implementasi Work_Item frontend.
- Pengguna meminta penambahan halaman, composite component, atau integrasi
  API ke frontend yang sudah ada.

Bukan untuk: inspeksi codebase saja, eksperimen sekali pakai, atau review
frontend yang sudah ada tanpa perubahan.

## Procedure

1. Baca dokumen dulu sebelum membuat file: `UI_Flow.md` (entry point, steps,
   States), `API_Contract.md` (endpoint, payload), `Work_Items/Frontend_Web.md`
   (scope WI), dan instruction konvensi frontend. Implementasikan hanya scope
   yang diminta; item Open/TBD dianggap keputusan yang harus dinyatakan
   eksplisit, bukan alasan berhenti.
2. Petakan UI_Flow → route. Setiap entry point menjadi satu route di
   `src/routes/` dengan path persis seperti yang tertulis di dokumen. Buat
   folder `features/<domain>` untuk setiap domain yang disentuh.
3. Periksa yang sudah ada sebelum membuat baru: `components/ui/`,
   `components/composite/`, `features/` lain, dan `lib/utils.ts`. Ikuti
   Component Usage Convention (primitive-first, composite-preferred);
   deviasi wajib disertai alasan singkat.
4. Bangun state tampilan sesuai daftar *States* di UI_Flow: loading, empty,
   error, success. Jangan lanjut ke langkah berikutnya bila salah satu state
   belum ditangani.
5. Integrasikan API lewat `services/` (satu fetch wrapper) + `queries.ts` per
   fitur (TanStack Query). Query key konsisten `['<domain>', id]`; tipe DTO di
   `types.ts` mengikuti API_Contract — jangan mengarang path atau field.
6. Untuk alur yang ditandai optimistic di UI_Flow (mis. drag & drop), terapkan
   update optimistik dan rollback saat server menolak; tampilkan error ke
   pengguna.
7. Validasi form dan penanganan error envelope mengikuti API_Contract; pesan
   error jangan membocorkan detail internal.
8. Verification gate sebelum melapor selesai: script `check`/`lint`/`build`
   yang ada di `package.json` harus hijau (jangan mengarang command), lalu
   buka route yang diubah dan uji state-nya. Setelah itu commit dengan pesan
   yang menyebut fitur/route.

## Pitfalls

- Menyimpan server state di store; server state harus di TanStack Query.
- Mengedit primitive shadcn-svelte secara manual — upgrade lewat CLI.
- Membuat komponen baru tanpa memeriksa `ui/` dan `composite/` dulu.
- Mengarang command, path, atau field API; selalu rujuk `package.json` dan
  `API_Contract.md`.
- Membuat route/file kosong untuk fitur yang belum diimplementasi.
- Mengabaikan state `empty`/`error` dari UI_Flow karena "nanti saja".
- Menduplikasi composite yang sudah ada (DataTable, ConfirmDialog, dll.) atau
  membuat abstraction layer yang tidak perlu.

## Verification

- Script `check`/`lint`/`build` di `package.json` hijau.
- Setiap entry point UI_Flow punya route yang bisa dibuka dan state-nya
  sesuai daftar States.
- Tidak ada `fetch` langsung di luar `services/`.
- Diff commit hanya menyentuh route/features yang diminta.

## References

- `instructions/frontend-convention.instruction.md` — aturan konvensi
  (struktur folder, component usage, naming, styling, a11y).
- `references/sveltekit-stack-notes.md` — peta penempatan & pola integrasi
  TanStack Query di SvelteKit.
