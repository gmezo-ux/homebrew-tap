#!/usr/bin/env bash
# Update Casks/netbirdwatcher.rb to the latest stable NetbirdWatcher release.
# No-op if already current, or if the release's DMG has not been uploaded yet.
# Requires: gh (GH_TOKEN set in CI), curl. Prints "updated=<version>" when it changes the cask.
set -euo pipefail
REPO="gmezo-ux/netbirdwatcher"
CASK="Casks/netbirdwatcher.rb"
sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

tag=$(gh release view --repo "$REPO" --json tagName --jq .tagName)
version="${tag#v}"
current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$CASK")
if [[ "$version" == "$current" ]]; then
  echo "cask already at $current"; exit 0
fi

dmg="NetbirdWatcher-$version.dmg"
if ! gh release view "$tag" --repo "$REPO" --json assets --jq '.assets[].name' | grep -qx "$dmg"; then
  echo "$tag has no $dmg yet; will retry on the next run"; exit 0
fi

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
gh release download "$tag" --repo "$REPO" -p "$dmg" -p SHA256SUMS.txt -D "$tmp"
sum=$(sha256 "$tmp/$dmg")
expected=$(awk -v f="$dmg" '$2==f {print $1}' "$tmp/SHA256SUMS.txt" 2>/dev/null || true)
if [[ -z "$expected" ]]; then
  echo "SHA256SUMS.txt does not list $dmg yet; will retry on the next run"; exit 0
fi
if [[ "$sum" != "$expected" ]]; then
  echo "checksum mismatch for $dmg: downloaded $sum, SHA256SUMS.txt says $expected" >&2; exit 1
fi

sed -i.bak -e "s/^  version \".*\"$/  version \"$version\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$sum\"/" "$CASK" && rm -f "$CASK.bak"
echo "updated=$version"
