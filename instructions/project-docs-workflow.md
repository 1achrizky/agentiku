# Project Docs Workflow

Konvensi struktur dokumen dan serah-terima untuk pipeline:

```
ticketing → project-docs → tech-docs → wi-builder
```

## Struktur direktori proyek

```
<Project>/
├── README.md                     # overview / PRD proyek
└── <MN1-Nama-Menu>/              # satu direktori per menu
    ├── README.md                 # overview menu
    └── Sprints/
        └── Sprint_<n>/
            ├── README.md         # overview sprint
            └── Technical/
                ├── UI_Flow.md
                ├── Data_Model.md
                ├── API_Contract.md
                └── Work_Items/
                    ├── Backend.md
                    ├── Frontend_Web.md
                    └── Frontend_Mobile.md
```

Aturan penamaan:

- Menu: `MN<n>-<Nama-Menu>` (contoh `MN1-Project-Overview`).
- Sprint: `Sprint_<n>` (mulai `1`).
- ID tiket: `TKT-<n>`.
- ID work item: `WI-BE-<n>`, `WI-FEW-<n>`, `WI-FEM-<n>`.

## Tanggung jawab per tahap

| Tahap | Input | Output | Serah-terima |
|---|---|---|---|
| `ticketing` | Issue mentah | Tiket terklasifikasi | Tiket + kategori ke `project-docs` |
| `project-docs` | Tiket | `README.md` proyek/menu/sprint | Path sprint ke `tech-docs` |
| `tech-docs` | Sprint README + tiket | `Technical/*.md` | Path `Technical/` ke `wi-builder` |
| `wi-builder` | Technical docs | `Work_Items/*.md` | Work item siap dikerjakan |

## Klasifikasi tiket

| Kategori | Perlakuan |
|---|---|
| **New Project** | Buat README proyek + menu + `Sprint_1`. |
| **Improvement / New Feature** | Update README terkait + buat sprint baru. |
| **Bug Fixing** | Update sprint yang ada; jangan buat sprint baru kecuali diminta. |

## Template ringkas

### `API_Contract.md`

1. **Endpoint Overview** — tabel: `#`, `Method`, `Endpoint`, `Status`
   (`CREATE`/`CHANGE`), `Roles`.
2. **Detail per endpoint** — `Notes`, `Authorization`, `Headers`, tabel
   `Field Rules` (`Field`, `Required`, `Type`, `Notes`), contoh `Request Body`
   (JSON), dan `Response` untuk status yang relevan (200/201/400/…).

### `Data_Model.md`

- Entitas, field, tipe, constraint, relasi, dan index yang diperlukan.
- Sertakan diagram relasi (Mermaid) bila membantu.

### `UI_Flow.md`

- Alur layar/langkah, state utama, error state, dan role yang mengakses.

### `Work_Items/*.md`

1. **Summary** — tabel: `ID`, `Title`, `Related API`, `Status`.
2. **Detail** — per work item: `Status`
   (`TODO`/`PROGRESS`/`REVIEW`/`DONE`), `Related API`, `Description`,
   `Acceptance Criteria`.

## Definisi selesai

- Semua path yang dirujuk benar-benar ada.
- ID tiket dan work item konsisten antar-file.
- Tidak ada endpoint/work item yatim: setiap item merujuk balik ke kebutuhan
  tiket atau sprint.
- Dokumen ditulis dalam bahasa tiket.
