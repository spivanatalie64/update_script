#!/usr/bin/env bash
# Install shutdown-update for the current user.
#
# why user-local by default: it has to run as the desktop user (so it can open
# mate-terminal and get a polkit poweroff), so ~/.local is the right place.
# PREFIX=/usr/local ./install.sh for a system-wide install.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
prefix="${PREFIX:-$HOME/.local}"

install -Dm755 "$here/shutdown-update" "$prefix/bin/shutdown-update"
install -Dm644 "$here/shutdown-update.desktop" \
    "$prefix/share/applications/shutdown-update.desktop"

# why: refresh the menu entry cache so the launcher shows it right away
# instead of after the next login. Optional — not every system has the tool.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$prefix/share/applications" >/dev/null 2>&1 || true
fi

echo "installed: $prefix/bin/shutdown-update"
echo "menu entry: $prefix/share/applications/shutdown-update.desktop"
echo "test it with: shutdown-update --dry-run"
