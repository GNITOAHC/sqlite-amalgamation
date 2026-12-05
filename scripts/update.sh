#!/usr/bin/env bash
# Fetch the latest SQLite amalgamation from sqlite.org and update this repo.
#
# Usage: scripts/update.sh [--force]
#   --force   re-download even if VERSION already matches upstream
#
# When $GITHUB_OUTPUT is set, writes: updated, version, sha3, zip_path.
set -euo pipefail

FORCE=0
[[ "${1:-}" == "--force" ]] && FORCE=1

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_URL="https://sqlite.org"
FILES=(sqlite3.c sqlite3.h sqlite3ext.h shell.c)

output() {
  echo "$1=$2"
  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then echo "$1=$2" >>"$GITHUB_OUTPUT"; fi
}

# The download page embeds machine-readable lines like:
# PRODUCT,3.54.1,2026/sqlite-amalgamation-3540100.zip,2990966,<sha3-256>
line="$(curl -fsSL --retry 3 "$BASE_URL/download.html" |
  grep -E '^PRODUCT,[0-9.]+,[0-9]+/sqlite-amalgamation-[0-9]+\.zip,' | head -n1 || true)"
if [[ -z "$line" ]]; then
  echo "error: could not find amalgamation entry on $BASE_URL/download.html" >&2
  exit 1
fi
IFS=, read -r _ version rel_url size sha3 <<<"$line"

current="$(cat "$ROOT/VERSION" 2>/dev/null || true)"
echo "upstream: $version  local: ${current:-none}"
output version "$version"
output sha3 "$sha3"

if [[ "$current" == "$version" && $FORCE -eq 0 ]]; then
  echo "Already up to date."
  output updated false
  exit 0
fi

work="${RUNNER_TEMP:-$(mktemp -d)}/sqlite-$version"
rm -rf "$work" && mkdir -p "$work"
zip="$work/$(basename "$rel_url")"

echo "Downloading $BASE_URL/$rel_url"
curl -fsSL --retry 3 -o "$zip" "$BASE_URL/$rel_url"

actual_size="$(wc -c <"$zip" | tr -d ' ')"
if [[ "$actual_size" != "$size" ]]; then
  echo "error: size mismatch (expected $size, got $actual_size)" >&2
  exit 1
fi
actual_sha3="$(python3 -I -c 'import hashlib,sys; print(hashlib.sha3_256(open(sys.argv[1],"rb").read()).hexdigest())' "$zip")"
if [[ "$actual_sha3" != "$sha3" ]]; then
  echo "error: SHA3-256 mismatch (expected $sha3, got $actual_sha3)" >&2
  exit 1
fi
echo "Checksum OK ($sha3)"

unzip -q "$zip" -d "$work/x"
src="$(dirname "$(find "$work/x" -name sqlite3.c | head -n1)")"
for f in "${FILES[@]}"; do
  cp "$src/$f" "$ROOT/$f"
done
echo "$version" >"$ROOT/VERSION"

output updated true
output zip_path "$zip"
echo "Updated to SQLite $version"
