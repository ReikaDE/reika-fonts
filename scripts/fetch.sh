#!/bin/bash
# SPDX-FileCopyrightText: 2026 ReikaDE contributors
# SPDX-License-Identifier: MIT
#
# Downloads the PKGBUILD's sources into build/sources, checks them against its
# sha256sums, and copies the fonts to build/fonts. The PKGBUILD is the only
# place the pinned files and their checksums are listed.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=SCRIPTDIR/../packaging/arch/PKGBUILD
source "$here/packaging/arch/PKGBUILD"
# shellcheck disable=SC2154 # source and sha256sums come from the PKGBUILD
[ "${#source[@]}" -eq "${#sha256sums[@]}" ] || { echo "source/sha256sums length mismatch" >&2; exit 1; }

mkdir -p "$here/build/sources" "$here/build/fonts"
cd "$here/build/sources"
for i in "${!source[@]}"; do
  name=${source[$i]%%::*}
  url=${source[$i]#*::}
  if ! echo "${sha256sums[$i]}  $name" | sha256sum --quiet -c - 2>/dev/null; then
    curl -fsSL -o "$name.part" "$url"
    mv "$name.part" "$name"
    echo "${sha256sums[$i]}  $name" | sha256sum --quiet -c -
  fi
done
cp ChakraPetch-*.ttf "$here/build/fonts/"
echo "fetch: ${#source[@]} files verified"
