# Rust / Axum service patterns

Stack that holds together: `axum` 0.8, `tokio` (full), `sqlx` 0.8 with
`runtime-tokio`, `tls-rustls`, `postgres`, `uuid`, `chrono`; `utoipa` 6;
`utoipa-swagger-ui` 10 with the `axum` feature; `tower-http` 0.6.

## Layout

```text
src/
  main.rs            # wiring + server lifecycle
  lib.rs             # module declarations + router
  config.rs, state.rs, router.rs
  platform/          # database, auth primitives, Identity
  shared/            # error mapping, response envelopes, validation
  middleware/        # bearer auth, request id
  module/<feature>/  # handler, service, repository, dto, model
  bin/seed.rs, bin/mockdata.rs
migrations/          # versioned SQL
tests/               # real HTTP + real DB
```

## HTTP contract

- A custom `ValidJson<T>` extractor implementing `FromRequest<S>` with
  `type Rejection = ApiError` keeps malformed JSON inside the project error
  envelope; a plain `Json<T>` extractor returns the framework's default
  rejection shape.
- Map domain errors to HTTP in one place with `IntoResponse`; services return
  domain errors and never see status codes.
- For a handler that serves both list and detail by presence of query `id`,
  choose the mode before validating query keys — the allowed key sets differ.

## Middleware

- In tower-http 0.6 the request-id layer is
  `SetRequestIdLayer::x_request_id(MakeRequestUuid)`.
- Use `TimeoutLayer::with_status_code(StatusCode::REQUEST_TIMEOUT, duration)`.
- Copy the Authorization header into an owned `String` before inserting a
  token extension; otherwise the immutable header borrow conflicts with
  `request.extensions_mut()`.

## Database

- `sqlx::raw_sql(sql).execute(&mut *tx)` runs multi-statement migration files;
  `query()` uses prepared statements and rejects several statements at once.
- Create the migration bookkeeping table with `CREATE TABLE IF NOT EXISTS`
  before the version lookup so a fresh database works on the first run.
- Prefer runtime `query_as::<_, (...)>` with `.bind()` over compile-time
  macros so builds do not need a database connection.
- `array_agg` maps to `Vec<String>`; use `COALESCE(..., '{}'::text[])` to keep
  the empty array typed.

## Auth

- Argon2id via `argon2` 0.5. Both `SaltString::generate(&mut OsRng)` and
  `OsRng.fill_bytes` need `use rand_core::RngCore` in scope.
- Store the SHA-256 hash of an opaque token, never the raw token; logout
  deletes the session row, which invalidates the token immediately.

## OpenAPI / Swagger

- In utoipa 6, `components(...)` accepts only `schemas` and `responses`. Add
  an auth scheme with `modifiers(&SecurityAddon)` where `SecurityAddon`
  implements `utoipa::Modify` and inserts a `SecurityScheme::Http(...)`.
- The modifier parser expects `&Ident`, so write `modifiers(&Addon)`.
- Call sites of `ApiDoc::openapi()` need `use utoipa::OpenApi;` in scope.
- OpenAPI cannot express two GET operations on one path. When a single handler
  serves list and detail via query `id`, document one GET carrying all query
  parameters and explain the mode switch in its description.
- Mount with `SwaggerUi::new("/swagger-ui").url("/api-docs/openapi.json", ApiDoc::openapi())`
  outside the authenticated router so the docs remain reachable.

## Testing and build hygiene

- In-process server pattern: bind `TcpListener` to `127.0.0.1:0`, read
  `local_addr()` for the base URL, then spawn `axum::serve(listener, router)`.
- Give `reqwest` dev-dependencies `default-features = false` plus `rustls-tls`
  so tests do not depend on native TLS libraries.
- Clippy's `too_many_arguments` triggers above seven parameters; group optional
  patch fields into an input struct.
- With more than one binary, set `default-run` in `Cargo.toml` so `cargo run`
  starts the API rather than a seeder.
