#!/usr/bin/env bash

set -euo pipefail

TPL="$(dirname "${BASH_SOURCE[0]}")/template"
REPO="https://repo.yandex.ru/yandex-browser/deb"

echo "### Checking for yandex-browser updates..."

LATEST=$(curl -fsSL "$REPO/dists/stable/main/binary-amd64/Packages" \
	| awk '/^Package: / { p = ($2 == "yandex-browser-stable") }
	       p && /^Version: / { v = $2 }
	       END { print v }')

if [[ ! $LATEST =~ ^[0-9.]+-[0-9]+$ ]]; then
	echo "Error: unexpected version: '$LATEST'" >&2
	exit 1
fi

CURRENT="$(sed -n 's/^version=//p' "$TPL")-$(sed -n 's/^timestamp=//p' "$TPL")"
echo "Latest: $LATEST, current: $CURRENT"

if [ "$LATEST" = "$CURRENT" ]; then
	echo "No new version to release"
	exit 0
fi

VERSION=${LATEST%-*}
TIMESTAMP=${LATEST##*-}
DEB_URL="$REPO/pool/main/y/yandex-browser-stable/yandex-browser-stable_${LATEST}_amd64.deb"

echo "Calculating checksum..."
CHK=$(curl -fsSL "$DEB_URL" | sha256sum | awk '{print $1}')

sed -i -e "s/^version=.*/version=$VERSION/" \
	-e "s/^timestamp=.*/timestamp=$TIMESTAMP/" \
	-e "s/^revision=.*/revision=1/" \
	-e "s/^checksum=.*/checksum=$CHK/" "$TPL"

echo "NEW_VERSION=$VERSION" >> "${GITHUB_ENV:-/dev/null}"
echo "### Done! yandex-browser updated to $VERSION"
