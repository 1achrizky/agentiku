# Rust Backend Convention

Aturan konvensi untuk backend Rust. Berlaku untuk semua proyek Rust kecuali
dikustomisasi di tingkat proyek.

## Prinsip umum

- Ikuti `rustfmt` dan `clippy` tanpa exception; jangan tambahkan `#[allow]`
  kecuali disertai alasan komentar.
- Tulis kode idiomatik: hindari `unwrap()`/`expect()` di production code
  (boleh di test), hindari `clone()` sebagai pengganti ownership yang benar.
- Preferensi mengikuti "the book" resmi dan API guidelines
  (`https://rust-lang.github.io/api-guidelines/`).
- Jangan menambah dependency jika belum dibutuhkan. Bawaan: `tokio`
  (async runtime), `serde` (serialisasi), `tracing` (logging).

## Struktur proyek

Struktur di bawah ini **kanonik**: semua proyek Rust harus memakainya apa
adanya, supaya perpindahan antar proyek tidak perlu belajar ulang. Nama file
dan direktori jangan diubah-ubah per proyek.

```
<project>/
├── Cargo.toml                  # dependency + binary target; workspace hanya bila perlu
├── README.md                   # cara run, cara test, kredensial & sample ID contoh
├── .env.example                # template config; .env tidak pernah di-commit
├── .gitignore                  # /target, .env, *.db, artefak test
├── migrations/                 # migrasi ter-versioned, tidak pernah diubah setelah terpakai
│   └── <timestamp>_<nama>.sql
├── src/
│   ├── main.rs                 # bootstrap saja: load config, init tracing, run migrasi, start
│   ├── config.rs               # parse env → struct Config (fail-fast saat startup)
│   ├── error.rs                # AppError (thiserror) + satu IntoResponse
│   ├── routes.rs               # deklarasi seluruh route di satu tempat
│   ├── db.rs                   # connection pool + bootstrap migrasi
│   ├── handlers/               # HTTP: validasi input, panggil service, mapping response
│   │   └── <fitur>.rs          # per fitur: project.rs, task.rs, auth.rs
│   ├── services/               # business logic; tidak tahu HTTP maupun SQL
│   │   └── <fitur>.rs
│   ├── repositories/           # satu-satunya tempat query DB
│   │   └── <fitur>.rs
│   ├── models/                 # struct domain + row DB (satu file per entitas bila perlu)
│   ├── dto/                    # request/response payload (serde)
│   ├── middleware/              # auth, logging request, dll.
│   └── bin/
│       └── seed.rs             # mock data: bin terpisah, idempotent, dijalankan manual
└── tests/                      # integration test: server in-process + DB nyata
    └── <alur>.rs               # per alur: happy_path.rs, auth.rs, tenant.rs
```

Aturan struktur:

- **Satu nama fitur, satu file di tiap layer**: `handlers/<fitur>.rs`,
  `services/<fitur>.rs`, `repositories/<fitur>.rs`, `dto/<fitur>.rs`. Nama yang
  sama memudahkan menelusuri satu endpoint dari HTTP sampai query.
- Cross-cutting yang dipakai banyak fitur (envelope response, error bersama,
  validasi umum) boleh di modul `shared` di dalam layer terkait; kode yang
  bergantung platform (pool DB, penandatangan token) di `db.rs`/`middleware/`.
- Satu crate tunggal dulu; pecah jadi workspace hanya saat build time atau
  dependensi mulai terasa berat.
- Jangan letakkan logika bisnis di `handlers` — hanya validasi input,
  pemanggilan service, dan mapping response.
- File/direktori yang belum terpakai jangan dibuat kosong; scaffold saat
  fiturnya benar-benar diimplementasi.

## Penanganan error

- Definisikan satu `AppError` enum dengan `thiserror`; satu varian per
  kategori kegagalan (bukan per baris kode).
- Map error internal ke HTTP di satu tempat (`IntoResponse`), jangan
  sebar `StatusCode` di seluruh service.
- Error yang ditampilkan ke client jangan membocorkan detail internal
  (SQL, path file, stack trace). Log detail lengkapnya di server.
- Gunakan `anyhow::Result` hanya di binary/`main` dan test — bukan di
  library/service yang diekspos.

## Konfigurasi & rahasia

- Semua config dari environment variable via `config.rs`; sediakan
  `.env.example` yang selalu sinkron.
- Tidak ada secret literal di kode atau repo. Rujuk via nama variabel.
- Validasi config saat startup (fail-fast), jangan saat request pertama.

## Logging & observability

- Pakai `tracing` (`#[instrument]` pada service/handler penting), bukan
  `println!`/`log`.
- Setiap request log minimal: method, path, status, latency.
- Jangan log payload penuh yang mengandung data sensitif (password, token).

## Database

- Semua query lewat `repositories/`; tidak ada SQL di `handlers`/`services`.
- Selalu tangani error query — jangan skip `Result`.
- Transaksi untuk operasi multi-query yang harus atomik.
- Gunakan migrasi ter-versioned (`sqlx migrate` atau setara); jangan
  ubah skema manual di produksi.

## Async

- Runtime: `tokio`. Jangan blokir runtime thread — `spawn_blocking` untuk
  kerja CPU/IO sinkron yang lama.
- Jangan hold `std::sync::Mutex` across `.await`; pakai tokio-aware lock
  bila benar-benar perlu.
- Connection pool untuk DB dan HTTP client; jangan buat klien baru per
  request.

## API (axum sebagai default)

- Route dideklarasikan di satu tempat (`routes.rs`).
- Validasi input di batas request (extractor / validator), bukan di
  service.
- Response konsisten: envelope error seragam, status code tepat
  (201 untuk create, 404 untuk not found, 422 untuk validasi).
- Auth via middleware; handler hanya membaca identitas yang sudah
  diverifikasi.

## Testing

- Unit test di modul yang sama (`#[cfg(test)]`), integration test di
  `tests/`.
- Test business logic di service dengan mock/stub repository, bukan
  test DB sungguhan.
- Sebelum selesai: `cargo fmt --check`, `cargo clippy -- -D warnings`,
  `cargo test` harus hijau.

## Serah-terima ke agent lain

- Sertakan: struktur crate, cara menjalankan (`cargo run`), cara test,
  dan status `fmt`/`clippy`/`test`.
- Sebutkan dependency utama di `Cargo.toml` bila agen berikutnya perlu
  memahami stack.
