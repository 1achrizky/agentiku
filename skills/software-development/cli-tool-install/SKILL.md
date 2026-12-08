---
name: cli-tool-install
description: "Use when installing repo tools. Inspect, configure, verify."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos]
metadata:
  hermes:
    tags: [install, setup, npm, cli, configuration, service, bot]
    category: software-development
    related_skills: [github]
---

# Installing third-party CLI tools and self-hosted services

## When to Use

Use when the user asks to install a tool — by bare package name, repo, npm link, or GitHub URL — especially when it ships as a package with its own config file and a backing service. Not for building or modifying code in an existing repo (use the relevant software-development skill).

## Procedure

1. **Normalize the link.** Strip `?utm_*` query strings and `#fragment` anchors — a README anchor like `#track-existing-session` is a documentation deep-link, not a special install mode. Identify the real distribution channel (published package vs source build vs release binary) from the README and build manifest.

2. **Inspect before changing anything.** Shallow-clone the repo into a temp dir and read the README (prerequisites, quick start, config location), the package manifest (published name, `bin` entry, engine constraints, scripts), `.env.example` (candidate keys), and the config-loading source (required keys, app-data path). Do this before installing; it decides the install command and avoids a second attempt.

3. **Install via the documented channel**, preferring the published package over building from source. For global npm CLIs use `npm install -g <pkg>`; confirm the `bin` is on PATH with `which <cmd>` and that `--help` works. See `references/npm-registry-mirrors.md` if the registry refuses the package.

4. **Derive required config from the loader source, not the example file.** Grep the config module for required getters, `throw` calls, and the app-home/path resolver. Write only the required keys plus those for the chosen backend mode. Keep secrets in the tool's own app-data config file — never in chat output or a browser form.

5. **Start the backing service before its consumer.** For tools that talk to a local daemon, start the daemon with its own CLI and read its generated credentials from that CLI (e.g. `<tool> service get password`) instead of inventing them. Note the default API URL the tool expects for that mode.

6. **Check the runtime display requirement before launching.** For a desktop/Electron app, check `$DISPLAY`, `$WAYLAND_DISPLAY`, and `/tmp/.X11-unix` first. An exit with `Missing X server or $DISPLAY` means the install succeeded and only the display is missing — verify the package independently before reinstalling. On a headless host, provision a virtual display and VNC per `references/headless-gui-services.md`.

7. **Verify with two independent signals.** Check process status *and* read the log file for explicit started/ready/connected lines. An exit code of 0 only proves a daemon forked; it does not prove it connected. For a GUI app, also confirm the window is actually drawn — see `references/headless-gui-services.md`.

8. **Report facts, not intentions.** State what is running, the config path, the actual log lines proving startup, and any persistence caveat (no auto-start on reboot, skipped install scripts) with a concrete offer to fix it. When the offer splits into a self-contained step and a step needing the user's credentials, do the self-contained step instead of blocking on clarification.

## Pitfalls

- A `#anchor` on a repo link is a doc deep-link; confirm it against README headings before treating it as a product variant.
- Read required env vars from the config loader source: example `.env` files can annotate as optional keys the code actually throws on at startup. (Why: a missing required key causes a startup crash loop that looks like a bad install.)
- Ask the user for external secrets (bot tokens, user IDs) instead of guessing; derive internal service credentials from the service CLI. (Why: guessed credentials give a running process that silently fails to authenticate.)
- Check standard install directories (`~/.local/bin`, tool-specific `~/.<tool>/bin`, npm global bin) before editing PATH: many tools auto-discover their dependencies there. (Why: needless PATH edits hide the real layout and break on upgrade.)
- Verify a daemon by its log lines, not `status` alone: status reports running as soon as the process forks. (Why: connection failures surface only in the log.)
- Start long-lived services (Xvfb, VNC, daemons) with `terminal(command=..., background=true)`, not shell `nohup ... &` wrappers — the terminal tool rejects shell background wrappers, and a tracked session gives you a handle to poll. (Why: untracked processes cannot be checked or cleaned up reliably.)

## References

- `references/npm-registry-mirrors.md` — retrying an install refused by the configured npm mirror.
- `references/headless-gui-services.md` — running and verifying a desktop app when the host has no display.
