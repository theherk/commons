#!/usr/bin/env bash
# yanker.sh: Pick something and copy its full path to the clipboard.
# Kinds: projects (zop), notes (brain or dnbrain vault via the obsidian cli).
# Internal: --list <vault> prints note paths for the native rex picker.
set -euo pipefail

if [ "${1:-}" = "--list" ]; then
    obsidian vault="$2" files ext=md
    exit 0
fi

KIND=$(printf '%s\n' projects notes | fzf --reverse --prompt "yank> ") || exit 0

case "$KIND" in
projects)
    selection=$(zop list --json --no-tilde | jq -r '.projects[] | [.id, .path] | @tsv' | fzf --reverse --tiebreak=index --delimiter=$'\t' --with-nth=1) || exit 0
    path="${selection#*$'\t'}"
    ;;
notes)
    VAULT=$(printf '%s\n' brain dnbrain | fzf --reverse --prompt "vault> ") || exit 0
    note=$(obsidian vault="$VAULT" files ext=md | fzf --reverse --prompt "note> ") || exit 0
    root=$(obsidian vault="$VAULT" vault info=path)
    path="$root/$note"
    ;;
esac

printf '%s' "$path" | pbcopy
