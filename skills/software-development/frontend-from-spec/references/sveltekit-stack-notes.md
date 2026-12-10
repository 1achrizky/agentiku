# SvelteKit Stack Notes

Catatan penempatan untuk stack default SvelteKit + shadcn-svelte +
TanStack Query + Tailwind. Aturan main tetap di
`instructions/frontend-convention.instruction.md`.

## Peta cepat

| Kebutuhkan... | Letakkan di |
|---|---|
| Halaman/route | `src/routes/**/+page.svelte` (+ `+page.ts` bila perlu load) |
| Layout global (provider, shell) | `src/routes/+layout.svelte` |
| Primitive UI (Button, Input, Dialog) | `src/lib/components/ui/` (hasil CLI shadcn-svelte) |
| Komposit lintas fitur (DataTable, ConfirmDialog) | `src/lib/components/composite/` |
| Komponen spesifik fitur | `src/lib/features/<domain>/components/` |
| Hook query/mutation fitur | `src/lib/features/<domain>/queries.ts` |
| Panggil HTTP | `src/lib/services/` |
| Tipe DTO | `src/lib/features/<domain>/types.ts` |
| State lintas fitur (auth, theme) | `src/lib/stores/` |

## Query key

- Format: `['<domain>', <id>]`, mis. `['board', projectId]`,
  `['tasks', taskId]`.
- Satu sumber kebenaran untuk key ada di `queries.ts` fitur; jangan
  menduplikasi literal key di komponen.
- Setelah mutation berhasil: invalidate key induknya (mis.
  `['board', projectId]`) supaya board, gantt, dan list menampilkan data
  terbaru.

## Penanganan state per halaman

Setiap route mengikuti daftar *States* di UI_Flow:

1. `loading` — placeholder/skeleton, bukan layar kosong.
2. `empty` — pesan + aksi (mis. tombol "Buat Task").
3. `error` — pesan dari envelope error + tombol retry.
4. `success` — konten.

## Reactivity TanStack Query

Cek versi `@tanstack/svelte-query` di `package.json` sebelum menulis kode;
pola reactive options berbeda antar versi. Contoh dasar:

```ts
createQuery({
  queryKey: ['board', projectId],
  queryFn: () => getBoard(projectId),
});
```

## Referensi resmi

- SvelteKit: https://svelte.dev/docs/kit
- shadcn-svelte: https://shadcn-svelte.com
- TanStack Query (Svelte): https://tanstack.com/query/latest/docs/framework/svelte
- Tailwind CSS: https://tailwindcss.com/docs
