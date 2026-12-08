---
name: backend-from-spec
description: "Use when spec docs call for a backend; build, test, commit."
version: 1.0.0
author: Nous Research
license: MIT
metadata:
  hermes:
    tags: [backend, api, implementation, specification, rust, testing]
    category: software-development
---

# Backend From Spec

Implement a backend whose requirements live in repository documents: project
README, sprint/module docs, API contracts, and an existing language convention
file. The deliverable is a working, verified service plus a commit — not a plan,
a stub, or a description of one.

## When to Use

- A repository contains requirements documents (README, sprint docs, API
  contracts) and the user asks for the backend to be built from them.
- The request names a stack, a database, a convention document to write, or a
  bounded slice of the docs to implement.
- The user asks to add API docs, mock data, or tests to such a backend.

Do not use for pure codebase inspection, a throwaway experiment, or a single
review of an existing service.

## Procedure

1. Read the source docs before creating files. Identify the exact requested
   scope and implement only that. Treat every item the contract marks Open or
   Proposal as a decision to make explicitly, not a reason to stop.
2. Settle the repository boundary first. If the backend must be its own repo,
   run `git init -b main` inside the subdirectory, set `user.name` and
   `user.email` locally when no global identity exists, and add `.gitignore`
   for secrets and build output. Leave the parent repo untouched unless asked;
   report that it shows the nested directory as untracked.
3. Write the convention/guideline document as the first artifact. Mirror the
   section order and HTTP rules of the existing convention file, adapted to the
   chosen stack, so the two documents never contradict each other.
4. Scaffold by feature, not by global layers: each feature owns handler,
   service, repository, dto, and model. Put cross-cutting code in `shared`
   (errors, response envelopes, validation) and `platform` (database, auth).
   Dependency flows handler -> service -> repository -> database; handlers
   never touch the connection pool.
5. Enforce the contract at the boundary: documented query parameters only,
   identifiers in query strings instead of path segments, consistent success
   and error envelopes, exact status codes, server-side tenant checks, and soft
   delete where specified.
6. Make migrations self-bootstrapping and build-independent: create the
   bookkeeping table before checking versions, run multi-statement SQL with a
   raw/unprepared executor, and use runtime queries with bound parameters so a
   build never needs a live database URL.
7. Test against a real database and a real in-process HTTP server. Bind
   `127.0.0.1:0`, spawn the server in a task, reset the test DB in setup, and
   cover happy path, validation, authentication, authorization, cross-tenant
   access, and conflict. With one shared DB, keep a single comprehensive flow
   test so parallel truncation cannot corrupt another test.
8. Add interactive API docs when requested. Mount the UI outside the auth
   layer and give protected operations an auth scheme so the in-page
   authorization control works.
9. Seed mock data with a separate idempotent binary and configurable count and
   password. Keep it out of deterministic test setup: run it at the end of a
   flow test or behind an opt-in env flag. Document credentials and sample IDs.
10. Verification gate before reporting done: formatter check, linter with
    warnings denied, full test suite, then actually start the binary and hit
    health and login endpoints with curl. Only then commit.

## Pitfalls

- Read the existing convention doc before drafting a new one; a parallel
  contract confuses reviewers more than a missing section.
- Record decisions for Open items in the README with a short rationale; an
  undocumented deviation reads as a bug later.
- When a separate repo is requested, initialize Git in the subdirectory rather
  than the parent; changing the parent's history was not requested.
- A compile check does not exercise startup migrations and seeding — start the
  binary once before declaring the backend working.
- Mock data in test setup changes counts that earlier assertions depend on;
  seed after those assertions or into a second database.
- When a derive macro rejects attribute syntax, read the macro crate's own
  source in the local registry before guessing again; each guess costs a
  compile cycle.

## References

- `references/rust-axum-service.md` — concrete Rust/Axum/SQLx/utoipa patterns
  for a spec-driven API service.
