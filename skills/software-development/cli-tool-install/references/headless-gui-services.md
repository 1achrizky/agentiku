# Running a GUI app on a headless host

Use when the installed tool is a desktop/Electron app but the host has no display. Installing the package is not the same as it being runnable.

## Detect before diagnosing

Check `echo "${DISPLAY:-<unset>}"`, `$WAYLAND_DISPLAY`, `/tmp/.X11-unix`, and `command -v Xvfb`. A GUI binary that exits with `Missing X server or $DISPLAY` installed successfully — the failure is display, not packaging. Verify the install independently (package-manager status, binary path, version marker) before touching the package.

## Virtual display + VNC recipe

```bash
Xvfb :99 -screen 0 1920x1080x24 -ac +extension GLX +render -noreset
DISPLAY=:99 /path/to/app
x11vnc -display :99 -localhost -forever -shared -rfbport 5900 -nopw
```

- Start each command with `terminal(command=..., background=true)` so the session tracks it; shell `nohup ... &` wrappers are rejected.
- Confirm with `xdpyinfo` (`dimensions: 1920x1080 pixels`) and `ss -ltnp | grep 5900`.
- Bind VNC to localhost only and expose it through `ssh -L 5900:localhost:5900 <host>` plus a VNC client. Never publish an unauthenticated VNC port on a public interface.
- Wrap the trio in an idempotent restart script that guards each start with `pgrep -x <name>`, and tell the user it is the recovery path if session-managed processes are cleaned up.

## Verify rendering, not just process liveness

```bash
DISPLAY=:99 xwd -root -silent > screen.xwd
convert screen.xwd screen.png   # ImageMagick; PIL cannot decode XWD
```

Load `screen.png` with `vision_analyze` and check that the app window is actually drawn, not a blank desktop. `xwininfo -root -tree` (window titles and geometry) is a second independent signal.

## First-launch state

A freshly installed app may open a changelog / what's-new modal instead of its main UI. That is a normal first-run state, not a broken launch.
