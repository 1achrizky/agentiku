# npm registry mirrors

Symptom: `npm install -g <pkg>` fails with `EALLOWREMOTE` / "Fetching packages of type `remote` have been disabled", refusing a tarball URL on the configured mirror (e.g. a Tencent npm mirror).

Fix: bypass the mirror for that install rather than changing global config:

```bash
npm config get registry                       # confirm the configured mirror
npm install -g <pkg> --registry=https://registry.npmjs.org
```

Pass the flag per install — do not rewrite the user's global npm registry for one package. (Why: a global change silently reroutes every future install and is harder to reverse than one flag.)

A postinstall step may also be blocked by npm's script policy (`install scripts blocked ... allowScripts`). Re-run with `--allow-scripts=<pkg>` only when the tool genuinely needs that build step; most published CLIs work without it. Verify with `which <cmd>` and `<cmd> --help` before reporting success.

For an `npx <tool>` launcher that fails with the same `EALLOWREMOTE`, a registry flag may still be rewritten by the mirror. Fallback that needs no registry change: `npm pack <tool>` (pack succeeds even when npx's remote fetch is blocked), extract the tarball, then run its launcher directly with `node package/bin/<tool>.js`. This works because launchers that download their own release binary (e.g. from GitHub Releases) use plain Node HTTPS, not npm's fetch path — verify this by reading the launcher source first.
