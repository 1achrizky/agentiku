# Instructions

Aturan lintas-agent yang tidak bergantung pada satu skill. Dimuat sebagai
ambient instruction oleh harness yang mendukung.

- `global.md` — aturan perilaku umum (semua proyek).
- `project-docs-workflow.md` — struktur direktori & template pipeline dokumen.
- `rust-convention.instruction.md` — konvensi backend Rust (proyek Rust);
  di-auto-detect agent `backend-implementor` saat memilih framework.
- `frontend-convention.instruction.md` — konvensi frontend web (SvelteKit,
  shadcn-svelte, TanStack Query, Tailwind); di-auto-detect agent frontend
  saat memilih framework.

Jangan taruh prosedur spesifik tugas di sini; itu milik `skills/`. File di sini
hanya berisi aturan yang berlaku di banyak tugas.

## Cara memasang

| Harness | Mekanisme |
|---|---|
| OpenCode | array `instructions` di `opencode.jsonc` |
| Hermes | `AGENTS.md` proyek, atau `~/.hermes/SOUL.md` untuk persona global |
| Claude Code | `CLAUDE.md` (global atau proyek) |
| Codex | `AGENTS.md` (global atau proyek) |

`scripts/link.sh` mengurus OpenCode secara otomatis. Untuk harness lain,
lihat `../adapters/<harness>/README.md`.
