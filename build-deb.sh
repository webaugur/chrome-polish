#!/bin/bash
# Build the chrome-polish Debian package without root.
# Output: ~/Documents/Grok_Automation/chrome-polish/chrome-polish_<version>_all.deb
# Optional argument: output directory.
# Needs: bash, dpkg-deb (uses --root-owner-group when available), python3; fakeroot as fallback.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
SRC="$HERE/pkg"
OUT=${1:-$HOME/Documents/Grok_Automation/chrome-polish}
VERSION=$(sed -n 's/^Version: //p' "$SRC/DEBIAN/control")
DEB="$OUT/chrome-polish_${VERSION}_all.deb"

for f in "$SRC"/etc/opt/chrome/policies/managed/*.json; do
  python3 -m json.tool "$f" >/dev/null
done

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
cp -a "$SRC/." "$STAGE/"
find "$STAGE" -type d -exec chmod 0755 {} +
find "$STAGE" -type f -exec chmod 0644 {} +
chmod 0755 "$STAGE/usr/lib/chrome-polish/chrome-polish-gtk4-dark-pin" "$STAGE/DEBIAN/postinst"
mkdir -p "$OUT"
if dpkg-deb --help | grep -q -- '--root-owner-group'; then
  dpkg-deb --root-owner-group --build "$STAGE" "$DEB"
else
  fakeroot dpkg-deb --build "$STAGE" "$DEB"
fi
echo "Built $DEB"
