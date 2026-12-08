# Authoring Agents

## Rekomendasi: boleh nama sama dengan skill?

**Boleh, dan dalam pipeline ini memang disengaja.** Alasannya:

- Agent dan skill berada di namespace berbeda (`agents/` vs `skills/`), jadi
  tidak ada bentrok teknis.
- Artinya berbeda dan saling melengkapi:
  - **agent** = peran, kapan dipanggil, input/output, kontrak serah-terima;
  - **skill** = prosedur langkah demi langkah.
- Agent `project-docs` memanggil skill `project-docs`; tidak ada duplikasi.

Syaratnya:

1. Agent **wajib** merujuk skill, bukan menyalin prosedurnya.
2. Arti nama harus konsisten. Jika agent butuh perilaku yang berbeda dari skill,
   ganti nama agent (mis. `docs-editor`) daripada membingungkan.
3. Di jawaban ke pengguna, sebutkan konteksnya ("agent Project Docs" vs
   "skill project-docs") bila berpotensi ambigu.

Jika Anda tidak ingin nama sama sama sekali, alternatifnya: beri agent suffix
peran, mis. `project-docs-orchestrator`. Tetapi ini menambah nama tanpa
menambah kejelasan; pipeline saat ini memilih nama sama.

## Format kanonik

```markdown
---
name: nama-agent
description: "Kapan dipakai dan output akhirnya."
mode: subagent
---

# Nama Agent

## Role
## When invoked
## Inputs
## Outputs
## Procedure
## Handoff
## Skills
## Guardrails
```

`mode`: `subagent` (hanya dipanggil agent lain), `primary` (bisa jadi agent
utama), atau `all`.

Frontmatter ini kompatibel dengan:

| Harness | Field yang dipakai |
|---|---|
| OpenCode | `description`, `mode`; `name` menimpa ID dari nama file |
| Claude Code | `name`, `description`; `mode` diabaikan |
| Hermes | tidak ada file agent native; lihat di bawah |

Jangan memakai `tools`/`permissions` di format kanonik kecuali benar-benar
perlu — nama tool berbeda antar harness. Default: warisi semua tool.

## Agent vs profile di Hermes

Hermes tidak memakai file subagent seperti OpenCode/Claude. Ada dua cara:

### A. Satu profile + skills + `delegate_task` (rekomendasi untuk pipeline dokumen)

- Semua agent dijalankan sebagai brief delegasi dari satu profile.
- Agent definition dibaca sebagai prompt peran.
- Skill dipakai untuk prosedur.
- Cocok ketika output berupa dokumen dan tahap-tahapnya berurutan.

### B. Satu profile per agent (untuk isolasi)

Pakai jika agent butuh:

- model/provider berbeda;
- memory atau kredensial terpisah;
- jadwal/routine sendiri;
- berjalan lama secara independen.

Langkah:

```bash
hermes profile create tech-docs
# lalu isi SOUL.md profile dengan body agents/tech-docs.md
# dan batasi skills ke yang relevan
```

Jangan membuat profile per agent hanya karena ingin "rapi"; itu menambah
overhead operasional tanpa manfaat untuk pipeline berurutan.

## Kontrak serah-terima

Setiap agent harus mendefinisikan:

```
input:   apa yang harus tersedia
output:  file/direktori yang dihasilkan
handoff: field yang diteruskan ke agent berikutnya
done:    definisi selesai yang bisa diverifikasi
```

Tanpa kontrak, agent berikutnya akan menebak dan menghasilkan dokumen yang
tidak konsisten.

## Anti-pattern

- Agent yang menyalin seluruh prosedur skill.
- Agent tanpa output file yang jelas.
- Dua agent dengan output sama.
- Agent yang membuat keputusan milik tahap lain (mis. `project-docs` mendesain
  API).
- Memakai `tools`/`permissions` portabel padahal nama tool tiap harness beda.
