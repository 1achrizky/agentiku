# Adapters

Cara repo ini dipasang ke tiap harness. Format kanonik tidak diubah demi satu
harness; adapter yang menyesuaikan.

| Harness | Panduan | Otomatis oleh `link.sh` |
|---|---|---|
| Hermes | `hermes/README.md` | `skills.create_dir` |
| OpenCode | `opencode/README.md` | skills path, instructions, agents symlink |
| Claude Code | `claude/README.md` | skills + agents symlink (opt-in) |
| Codex | `codex/README.md` | `~/.codex/AGENTS.md` jika kosong (opt-in) |

## Perintah

```bash
scripts/link.sh                 # deteksi Hermes + OpenCode
scripts/link.sh --all           # semua harness
scripts/link.sh --opencode      # hanya OpenCode
scripts/link.sh --check         # lihat status
scripts/link.sh --dry-run       # tampilkan tanpa mengubah
scripts/unlink.sh --all         # lepas semua
```

## Prinsip

1. **Non-destruktif.** File pengguna di-backup sebelum ditulis; `AGENTS.md` yang
   sudah ada tidak ditimpa.
2. **Idempoten.** Jalankan berulang kali tanpa efek ganda.
3. **Bisa dilepas.** `unlink.sh` memulihkan kondisi sebelumnya.
4. **Satu sumber.** Semua adapter menunjuk ke repo, bukan menyalin isi.
