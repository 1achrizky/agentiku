# OpenCode Adapter

OpenCode membaca **satu** file config utama (`~/.config/opencode/opencode.jsonc`).
`scripts/link.sh --opencode` memperbarui file itu (dengan backup) dan membuat
symlink agent.

## Skills

`opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "skills": [
    "/home/ubuntu/agentic/skills",
    "/home/ubuntu/.hermes/skills"
  ],
  "instructions": [
    "/home/ubuntu/agentic/instructions/global.md"
  ]
}
```

Path kedua opsional: memberi OpenCode akses ke skill bawaan Hermes tanpa
memindahkannya ke repo.

## Agents

Simpan sebagai Markdown di:

```
~/.config/opencode/agents/<name>.md
```

`link.sh` membuat symlink `~/.config/opencode/agents` → `~/agentic/agents`.

Frontmatter yang dipakai OpenCode:

```yaml
---
name: ticketing          # opsional; menimpa ID dari nama file
description: "..."       # ditampilkan ke model saat memilih subagent
mode: subagent           # primary | subagent | all
---
```

Field tambahan (`skills`, `handoff`) diabaikan OpenCode dengan aman.

## Permissions (opsional)

Jika perlu membatasi akses, tambahkan di frontmatter agent atau config
`agents`:

```yaml
permissions:
  - action: edit
    resource: "docs/**"
    effect: allow
  - action: shell
    resource: "*"
    effect: deny
```

Jangan taruh permissions di format kanonik repo; tulis khusus di adapter ini
karena nama action berbeda antar harness.

## Verifikasi

```bash
opencode debug config    # pastikan skills & instructions muncul
opencode debug agents    # pastikan agent terdaftar
```

## Catatan

- Hanya `opencode.jsonc` yang dibaca; file `.jsonc` tambahan diabaikan.
- `link.sh --opencode` membuat backup `opencode.jsonc.bak.<timestamp>` sebelum
  menulis.
- `unlink.sh --opencode` memulihkan backup terbaru.
