#!/usr/bin/env bash
set -euo pipefail
if ! command -v python3 >/dev/null; then
    printf 'Python is required. On fresh Arch: sudo pacman -Syu --needed python git\n' >&2
    exit 1
fi
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$repo_dir/scripts/install.py" "$@"
