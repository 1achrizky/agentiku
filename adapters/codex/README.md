# Codex Adapter

Codex belum punya loader skill native. Yang bisa dipakai:

- `AGENTS.md` untuk instruksi (global atau per proyek);
- skill dirujuk sebagai dokumen dari `AGENTS.md` atau ditempel saat dibutuhkan.

## Instructions

`link.sh --codex` membuat:

```
~/.codex/AGENTS.md -> ~/agentic/instructions/global.md
```

hanya jika `~/.codex/AGENTS.md` belum ada. Jika sudah ada, file dibiarkan; Anda
bisa menambahkan baris berikut secara manual:

```markdown
## Skills

Prosedur ada di `~/agentic/skills/`. Muat file yang relevan sebelum
mengerjakan tugas:

- `docs/project-docs/SKILL.md`
- `docs/tech-docs/SKILL.md`
```

## Skills

Tidak ada mekanisme discovery. Dua pola yang bekerja:

1. **Rujuk path** dari `AGENTS.md` (paling murah).
2. **Tempel isi skill** ke prompt saat tugas membutuhkannya.

## Agents

Codex tidak punya file subagent. Gunakan body `agents/*.md` sebagai prompt peran
saat meminta Codex bertindak sebagai agent tertentu.

## Verifikasi

```bash
cat ~/.codex/AGENTS.md
```

## Catatan

- Jangan menyimpan salinan skill di `~/.codex`; rujuk repo agar tidak basi.
- Jika Codex menambahkan dukungan skill native di masa depan, tambahkan adapter
  di sini dan di `scripts/link.sh`.
