# Frontend Convention

Aturan konvensi untuk frontend web. Berlaku untuk semua proyek frontend
kecuali dikustomisasi di tingkat proyek.

## Stack profile (default)

- **Framework:** SvelteKit (Svelte 5, TypeScript strict, Vite).
- **UI:** shadcn-svelte — primitives berbasis bits-ui, dipasang via CLI.
- **Data & integrasi API:** TanStack Query for Svelte (server state).
- **Styling:** Tailwind CSS + design tokens (CSS variables).

Project boleh memakai stack lain; catat alasannya. Jangan mencampur konvensi
framework dalam satu project.

## Frontend Component Usage Convention

Ikuti prinsip **Primitive-First, Composite-Preferred**.

### Component Priority

1. **UI Library:** Always prioritize existing components from the selected tech stack (e.g. shadcn-svelte). Never recreate existing primitives.
2. **Existing Composite:** Reuse existing composite components whenever available (e.g. DataTable, TablePagination, ConfirmDialog, SearchableSelect, FormField).
3. **Compose Primitives:** If no suitable composite exists, compose it using existing UI library primitives.
4. **Custom Components:** Create custom components only when existing components cannot satisfy the requirement.

### Rules

- Use primitives for basic UI elements: Button, Input, Badge, Checkbox, Label, etc.
- Use composites for reusable patterns and complex interactions: DataTable, Pagination, Modal, FilterToolbar, DateRangePicker, etc.
- Keep business logic inside feature/domain components, not generic UI components.
- Do not duplicate existing components or create unnecessary abstraction layers.
- Inspect existing components and project documentation before implementation.
- Follow the selected tech stack, Svelte conventions, accessibility, and TypeScript standards.

**Core Principle:** Reuse Before Create, Compose Before Customize.

When deviating from these rules, provide a brief technical justification.

## Struktur proyek

Struktur di bawah ini **kanonik**: semua proyek frontend SvelteKit harus
memakainya apa adanya, supaya perpindahan antar proyek tidak perlu belajar
ulang. Nama file dan direktori jangan diubah-ubah per proyek.

```
<project>/
├── package.json                # script check/lint/build; jangan mengarang nama script
├── svelte.config.js            # adapter + alias $lib
├── vite.config.ts
├── tsconfig.json
├── .env.example                # template config (mis. VITE_API_URL); .env tidak di-commit
├── README.md                   # cara run, cara test, base URL API
├── static/                     # aset statis
└── src/
    ├── app.html                # shell HTML
    ├── app.css                 # tailwind + design tokens
    ├── app.d.ts                # tipe khas SvelteKit (env, session)
    ├── routes/                 # routing resmi SvelteKit; satu entry per halaman UI_Flow
    │   ├── +layout.svelte      # provider global (QueryClientProvider, theme, shell)
    │   └── projects/[projectId]/board/
    │       └── +page.svelte    # entry point: /projects/:projectId/board
    └── lib/                    # alias $lib
        ├── components/
        │   ├── ui/             # shadcn-svelte primitives — hasil CLI, jangan diedit manual
        │   └── composite/      # komposit lintas fitur: DataTable, ConfirmDialog, dll.
        ├── features/<domain>/  # satu domain satu folder (lihat aturan struktur)
        │   ├── components/     # komponen spesifik fitur (TaskCard.svelte)
        │   ├── queries.ts      # hook TanStack Query fitur
        │   └── types.ts        # tipe DTO fitur (dari API_Contract)
        ├── services/           # satu-satunya tempat panggil HTTP (fetch wrapper + endpoint)
        ├── stores/             # state global; hanya yang benar-benar lintas fitur
        └── utils.ts            # cn(), format tanggal, dll.
```

Aturan struktur:

- **Routing hanya di `routes/`.** Komponen tidak pernah jadi route. Path route
  mengikuti entry point yang tertulis di UI_Flow.
- **Satu domain, satu folder di `features/`.** Nama domain selaris dengan Menu
  Map dokumen: `projects`, `tasks`, `board`, `gantt`, `reports`. Setiap fitur
  memakai nama file yang sama di tiap domain (`queries.ts`, `types.ts`,
  `components/`).
- **`components/ui/` hanya untuk hasil CLI shadcn-svelte.** Upgrade atau
  hapus lewat CLI; edit manual hanya saat sangat perlu dan disertai alasan.
- **`components/composite/` untuk komponen komposit lintas fitur.** Satu
  komposit satu file (`DataTable.svelte`).
- **Logika bisnis di `features/<domain>/`, bukan di `ui/`/`composite/`.**
  Komponen generic tidak boleh tahu soal task, project, atau endpoint.
- **`services/` adalah satu-satunya tempat panggil HTTP.** `queries.ts`
  memanggil `services/`, tidak memanggil `fetch` langsung.
- **`stores/` hanya untuk state lintas fitur** (mis. auth, theme). Server
  state tidak boleh disimpan di store — pakai TanStack Query.
- File/direktori yang belum terpakai jangan dibuat kosong; scaffold saat
  fiturnya benar-benar diimplementasi.

## Penamaan

- Komponen: PascalCase, satu file per komponen (`TaskCard.svelte`).
- File non-komponen: camelCase (`queries.ts`, `utils.ts`).
- Variabel dan fungsi: camelCase; tipe dan enum: PascalCase.
- Query key TanStack: `['<domain>', <id>, ...]`, konsisten antar fitur.
- Nama harus bisa ditebak dari UI_Flow; hindari abbreviations yang tidak umum.

## Data & state

- **Server state** (list, detail, board) → TanStack Query; satu `queryKey`
  per resource.
- **Mutation** → `createMutation` + invalidasi query key terkait. Untuk alur
  yang ditandai optimistic di UI_Flow (drag & drop), terapkan update
  optimistik dan rollback saat server menolak.
- **Client state** → runes (`$state`) lokal di komponen; naik ke store hanya
  bila benar-benar butuh lintas fitur.
- **State tampilan** (loading / empty / error / success) wajib ditangani
  sesuai daftar *States* di UI_Flow; jangan tampilkan halaman kosong tanpa
  pesan.

## Integrasi API

- Base URL dari environment variable via `.env.example`; tidak ada URL
  hardcoded.
- Satu fetch wrapper di `services/` yang menangani base URL, header, dan
  mapping error envelope backend.
- Endpoint diikat dari `API_Contract.md` — jangan mengarang path atau field.
- Tipe request/response mengikuti `API_Contract.md` dan didefinisikan di
  `features/<domain>/types.ts`.

## Styling

- Utility-first dengan Tailwind; jangan menulis CSS global baru tanpa perlu.
- Warna, radius, dan spacing memakai design tokens (CSS variables), bukan
  nilai hardcoded per komponen.
- Dark mode mengikuti mekanisme shadcn-svelte yang sudah ada; jangan menulis
  toggle sendiri.

## Aksesibilitas & TypeScript

- Semua interaksi bisa dijalankan dengan keyboard; drag & drop harus punya
  alternatif (mis. menu "pindah status").
- Setiap input punya label; komponen custom memberi ARIA yang sesuai.
- Jangan membongkar primitive shadcn-svelte (sudah a11y via bits-ui).
- TypeScript strict; dilarang `any` tanpa alasan tercatat.
- Svelte 5: pakai runes; jangan mencampur `$:` dan runes dalam satu komponen.

## Verifikasi sebelum selesai

- Jalankan script yang memang ada di `package.json` (biasanya `check`,
  `lint`, `build`) — jangan mengarang command.
- `svelte-check` tanpa error type; lint hijau; build sukses.
- Buka route yang diubah dan pastikan state loading/empty/error tampil benar.

## Serah-terima ke agent lain

- Sertakan: stack yang dipakai, cara run/test, status check/lint/build, dan
  daftar route + folder `features/` yang dibuat.
- Sebutkan endpoint API yang diintegrasikan agar agent berikutnya bisa
  mencocokkannya dengan `API_Contract.md`.
