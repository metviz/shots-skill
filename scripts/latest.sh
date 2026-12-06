#!/usr/bin/env bash
# Print absolute paths of the N newest screenshots, newest first, one per line.
#   latest.sh [N]              N defaults to 1
#   latest.sh --set-dir DIR    save the screenshot folder (first-time setup)
# The folder comes from $SCREENSHOT_DIR, else the saved config. With neither,
# exits 3 and lists likely folders so the caller can ask the user to pick.
set -euo pipefail

conf="${XDG_CONFIG_HOME:-$HOME/.config}/shots/dir"

if [[ "${1:-}" == "--set-dir" ]]; then
  dir="${2:-}"
  dir="${dir/#\~/$HOME}"
  [[ -d "$dir" ]] || { echo "error: not a folder: $dir" >&2; exit 1; }
  mkdir -p "$(dirname "$conf")"
  (cd "$dir" && pwd) > "$conf"   # not realpath: missing on older macOS
  echo "saved: $(cat "$conf")"
  exit 0
fi

n="${1:-1}"
[[ "$n" =~ ^[1-9][0-9]*$ ]] || { echo "error: N must be a positive integer, got '$n'" >&2; exit 2; }

dir="${SCREENSHOT_DIR:-}"
[[ -n "$dir" || ! -f "$conf" ]] || dir=$(<"$conf")

if [[ -z "$dir" ]]; then
  echo "NOT_CONFIGURED: no screenshot folder saved yet. Existing candidates:" >&2
  # Linux: Pictures/Screenshots. macOS: Desktop. Windows: Pictures/Screenshots, often under OneDrive.
  for c in "$HOME/Pictures/Screenshots" "$HOME/OneDrive/Pictures/Screenshots" "$HOME/Screenshots" \
           "$HOME/Desktop" "$HOME/Pictures" "$HOME/Downloads"; do
    [[ -d "$c" ]] && echo "  $c" >&2
  done
  exit 3
fi
[[ -d "$dir" ]] || { echo "error: screenshot folder not found: $dir (re-run setup with --set-dir)" >&2; exit 1; }

# ls -t, not GNU find -printf: works the same on Linux, macOS (BSD) and Git Bash.
# -p marks folders with a trailing / so they drop out (e.g. ocr_txt/); names with
# spaces are fine because each line is one whole filename.
# sed not head: head closes the pipe early -> SIGPIPE under pipefail.
out=$(ls -tp "$dir" | grep -iE '\.(png|jpe?g|webp)$' | sed -n "1,${n}p" || true)
# On Windows (Git Bash) turn /c/Users/... into C:/Users/... so the Read tool accepts it.
command -v cygpath >/dev/null 2>&1 && dir=$(cygpath -m "$dir")

[[ -n "$out" ]] || { echo "error: no screenshots in $dir" >&2; exit 1; }
while IFS= read -r f; do printf '%s/%s\n' "${dir%/}" "$f"; done <<< "$out"
