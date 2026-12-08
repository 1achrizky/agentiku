---
name: tech-docs
description: "Buat Technical/: UI flow, data model, dan API contract per sprint."
version: 1.0.0
author: Agentic Repo
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [technical-design, api-contract, data-model, ui-flow, prd]
    category: docs
    related_skills: [project-docs, wi-builder]
---

# Tech Docs

Ubah sprint README + tiket menjadi kontrak teknis yang bisa langsung
diimplementasikan. Output selalu tiga file di `<Sprint>/Technical/`:
`UI_Flow.md`, `Data_Model.md`, `API_Contract.md`.

## When to Use

- `project-docs` sudah menghasilkan README proyek/menu/sprint.
- Sebuah sprint membutuhkan desain UI, model data, atau kontrak API sebelum
  work item dibuat.

Jangan pakai untuk menulis README/PRD (itu `project-docs`) atau memecah work
item (itu `wi-builder`).

## Inputs

- Path sprint: `<Project>/<Menu>/Sprints/Sprint_<n>/README.md`
- Tiket sumber: `Tickets/TKT-<n>.md`
- README proyek/menu untuk konteks dan penamaan
- Stack, database, dan pola auth yang sudah dipakai proyek (jika ada)

## Procedure

1. **Baca sprint README dan tiket.** Ekstrak aktor, alur utama, entitas, dan
   operasi yang dibutuhkan.
2. **Tentukan role & authorization.** Pakai role yang sudah ada di proyek
   (contoh: Admin Sekolah, Teacher, Student). Jangan menciptakan role baru tanpa
   kebutuhan yang eksplisit.
3. **Tulis `UI_Flow.md`.** Untuk tiap alur: layar, aksi, state (loading/empty/
   error), dan role yang boleh mengakses.
4. **Tulis `Data_Model.md`.** Entitas, field, tipe, constraint, relasi, index.
   Sertakan Mermaid ERD bila ada lebih dari satu entitas.
5. **Tulis `API_Contract.md`.** Selalu mulai dengan tabel Endpoint Overview,
   lalu detail per endpoint memakai template di bawah.
6. **Cek konsistensi.** Setiap operasi di UI harus punya endpoint; setiap
   endpoint harus dipakai minimal satu alur; setiap field di request/response
   harus ada di data model.
7. **Serahkan `Technical/` ke `wi-builder`.**

## Template `API_Contract.md`

### 1. Endpoint Overview

| # | Method | Endpoint | Status | Roles |
|---|---|---|---|---|
| 1 | POST | `/api/v1/<resource>` | CREATE | Admin Sekolah |
| 2 | PUT | `/api/v1/<resource>/:id` | CHANGE | Admin Sekolah |

`Status`: `CREATE` untuk endpoint baru, `CHANGE` untuk endpoint yang berubah.

### 2. Detail Endpoint

```markdown
## <Method> <path>

- **Notes:** <tujuan dan perilaku penting>
- **Authorization:** <SSO / role / policy>
- **Headers:** `Authorization: Bearer <token>`, `Content-Type: application/json`

### Field Rules

| Field | Required | Type | Notes |
|---|---|---|---|
| name | yes | string | max 120 |
| email | yes | string | unique |

### Request Body

```json
{
  "name": "Contoh",
  "email": "contoh@sekolah.id"
}
```

### Responses

**200 OK / 201 Created**

```json
{
  "id": "uuid",
  "name": "Contoh"
}
```

**400 Bad Request**

```json
{
  "error": "validation_failed",
  "fields": { "email": "already exists" }
}
```
```

## Template `Data_Model.md`

```markdown
# Data Model — Sprint <n>

## Entities

### <Entity>
| Field | Type | Constraints | Notes |
|---|---|---|---|
| id | uuid | PK | |
| name | string | not null, max 120 | |

## Relations
- <Entity A> 1—N <Entity B> (`a_id`)

## Indexes
- `<table>(<column>)` — alasan
```

## Template `UI_Flow.md`

```markdown
# UI Flow — Sprint <n>

## <Nama Alur>
- **Role:** <role>
- **Entry point:** <menu/halaman>
- **Steps:**
  1. <langkah>
  2. <langkah>
- **States:** loading / empty / error / success
- **API:** <method> <path> (lihat API_Contract.md)
```

## Pitfalls

- **Endpoint yatim.** Endpoint yang tidak dipakai UI, atau operasi UI tanpa
  endpoint.
- **Role tidak konsisten** dengan proyek.
- **Field tidak sinkron** antara request, response, dan data model.
- **Menulis implementasi** (kode) alih-alih kontrak.

## Verification

- Ketiga file ada di `<Sprint>/Technical/`.
- Tabel Endpoint Overview terisi dan setiap endpoint punya detail.
- Setiap alur UI merujuk endpoint yang ada.
- Setiap field request/response ada di data model.
