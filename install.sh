#!/usr/bin/env bash
# Install shutdown-update for the current user.
#
# why user-local by default: it has to run as the desktop user (so it can open
# mate-terminal and get a polkit poweroff), so ~/.local is the right place.
# sudo env PREFIX=/usr/local ./install.sh for a system-wide install.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
prefix="${PREFIX:-$HOME/.local}"
exec_path="$prefix/bin/shutdown-update"

# why generate Exec: desktop launchers resolve a bare command through the
# session PATH, which may not include a custom prefix. Point the installed
# entry at the absolute executable path, quoting/escaping it for Exec and then
# doubling backslashes for the desktop-entry string layer.
exec_escaped=$(printf '%s' "$exec_path" | sed \
    -e 's/\\/\\\\/g' \
    -e 's/"/\\"/g' \
    -e "s/\`/\\\\\`/g" \
    -e "s/\\\$/\\\\\$/g" \
    -e 's/%/%%/g')
exec_value="\"$exec_escaped\""
desktop_value=$(printf '%s' "$exec_value" | sed -e 's/\\/\\\\/g')
desktop_tmp=$(mktemp)
trap 'rm -f "$desktop_tmp"' EXIT
while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line == Exec=* ]]; then
        printf 'Exec=%s\n' "$desktop_value"
    else
        printf '%s\n' "$line"
    fi
done < "$here/shutdown-update.desktop" > "$desktop_tmp"

install -Dm755 "$here/shutdown-update" "$exec_path"
install -Dm644 "$desktop_tmp" \
    "$prefix/share/applications/shutdown-update.desktop"

# why: refresh the menu entry cache so the launcher shows it right away
# instead of after the next login. Optional — not every system has the tool.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$prefix/share/applications" >/dev/null 2>&1 || true
fi

echo "installed: $prefix/bin/shutdown-update"
echo "menu entry: $prefix/share/applications/shutdown-update.desktop"
echo "test it with: shutdown-update --dry-run"
