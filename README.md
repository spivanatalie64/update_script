# update_script

## shutdown-update

Updates the system in a `mate-terminal` window, then powers off.

- Runs `yay -Syyu` (or `pacman -Syyu` without yay), plus `flatpak update -y`
  and `snap refresh` when those are installed.
- Uses the askpass helper at `~/.local/bin/sudo-askpass.sh` if present so yay's
  internal sudo calls answer themselves; falls back to the terminal prompt.
- Logs every run to `~/.local/state/shutdown-update/update-<timestamp>.log`.
- After the update it shows OK/FAILED, counts down 10 seconds, then powers off.
  Ctrl+C during the countdown cancels the shutdown. A failed update still
  powers off — the failure is in the log and on screen.

### Install

```sh
./install.sh              # ~/.local/bin + ~/.local/share/applications
sudo env PREFIX=/usr/local ./install.sh   # system-wide (needs root)
```

This also installs an "Update & Shutdown" menu entry.

### Usage

```sh
shutdown-update                 # update in mate-terminal, then power off
shutdown-update --no-shutdown   # update only, keep the machine on
shutdown-update --dry-run       # show what would run, touch nothing
shutdown-update --countdown 30  # longer grace period before poweroff
```

### Why not a systemd shutdown hook?

The user session and any terminal are already torn down by the time a shutdown
unit could run, so nothing could be shown, and a stalled package upgrade there
would hang the poweroff. Doing the update as a visible step before the poweroff
keeps the user in the loop and lets Ctrl+C get them out before the machine goes
down.

### Dependencies

- `bash`
- `mate-terminal`
- `yay` or `pacman` (Arch)
- optional: `flatpak`, `snap`, `update-desktop-database`
