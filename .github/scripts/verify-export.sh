#!/usr/bin/env bash
# Compare the checksum list with the tracked files in this static export.
set -euo pipefail
export LC_ALL=C
cd "$(git rev-parse --show-toplevel)"

if [[ ! -f SHA256SUMS || -L SHA256SUMS ]]; then
  echo "Expected a regular SHA256SUMS file." >&2
  exit 1
fi

git ls-files -z -- . ':(exclude).github' ':(exclude).gitkeep' ':(exclude)SHA256SUMS' |
  while IFS= read -r -d '' path; do
    if [[ ! -f "$path" || -L "$path" ]]; then
      printf 'Expected a regular exported file at %q\n' "$path" >&2
      exit 1
    fi
    sha256sum -- "$path"
  done |
  sort |
  diff -u <(sort -- SHA256SUMS) -
