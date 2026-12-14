#!/bin/sh
# SPDX-FileCopyrightText: 2026 ReikaDE contributors
# SPDX-License-Identifier: MIT
#
# Checks font matching with this repository's fonts and rules installed the
# way the package installs them: a private fontconfig root whose conf.d is
# the system's plus our rule files, and whose font directories add
# build/fonts. A user's choice for Han text is checked through a private
# XDG_CONFIG_HOME, as Reika's settings write it.
# Nothing outside a temporary directory is changed.
# Weights use fontconfig's names: its numeric scale is not CSS's (weight=600
# would mean heavier than Black).
# Checks that need IBM Plex are skipped when ttf-ibm-plex is not installed,
# unless REQUIRE_ALL=1 (CI).
# Usage: tests/fontconfig.sh [RULE-FILE-NAME]   (the Japanese rule's name;
# default: the packaged one)
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
name=${1:-$(sed -n 's/^_conf=//p' "$here/packaging/arch/PKGBUILD")}
han=$(sed -n 's/^_han_conf=//p' "$here/packaging/arch/PKGBUILD")
system=${FONTCONFIG_SYSTEM_DIR:-/etc/fonts}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/conf.d" "$tmp/cache" "$tmp/home" "$tmp/user"
for f in "$system"/conf.d/*.conf; do
  [ -e "$f" ] && ln -s "$(readlink -f "$f")" "$tmp/conf.d/$(basename "$f")"
done
# The installed package's own rules, if any, are replaced by this checkout's.
ln -sf "$here/fontconfig/reika-japanese.conf" "$tmp/conf.d/$name"
ln -sf "$here/fontconfig/reika-han.conf" "$tmp/conf.d/$han"
cat > "$tmp/fonts.conf" <<CONF
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <dir>/usr/share/fonts</dir>
  <dir>$here/build/fonts</dir>
  <cachedir>$tmp/cache</cachedir>
  <include ignore_missing="yes">$tmp/conf.d</include>
</fontconfig>
CONF
# The system's 50-user.conf reads XDG_CONFIG_HOME: the empty one by default.
export FONTCONFIG_FILE="$tmp/fonts.conf" LC_ALL=C XDG_CONFIG_HOME="$tmp/home"

fail=0
expect() { # pattern format expected
  got=$(fc-match -f "$2" "$1")
  if [ "$got" = "$3" ]; then
    printf 'ok    %-34s %s\n' "$1" "$got"
  else
    printf 'FAIL  %-34s %s (expected %s)\n' "$1" "$got" "$3"
    fail=1
  fi
}
# First family in the sorted fallback list for a pattern.
expect_first() {
  got=$(fc-match -s "$1" family | head -n 1)
  if [ "$got" = "$2" ]; then
    printf 'ok    %-34s first fallback %s\n' "$1" "$got"
  else
    printf 'FAIL  %-34s first fallback %s (expected %s)\n' "$1" "$got" "$2"
    fail=1
  fi
}

# The design's families resolve to real fonts.
expect 'Chakra Petch' '%{family[0]} %{style[0]}' 'Chakra Petch Regular'
expect 'Chakra Petch:weight=medium' '%{family[0]} %{style[0]}' 'Chakra Petch Medium'
expect 'Chakra Petch:weight=semibold' '%{family[0]} %{style[0]}' 'Chakra Petch SemiBold'
if [ "${REQUIRE_ALL:-0}" = 1 ] || fc-list -q 'IBM Plex Mono'; then
  expect 'IBM Plex Mono:weight=medium' '%{family[0]} %{style[0]}' 'IBM Plex Mono Medium'
  expect 'IBM Plex Sans JP' '%{family[0]}' 'IBM Plex Sans JP'
  expect 'IBM Plex Sans JP:weight=medium' '%{family[0]} %{style[0]}' 'IBM Plex Sans JP Medium'
else
  echo "SKIP  IBM Plex checks (ttf-ibm-plex is not installed)"
fi
expect 'Noto Sans JP' '%{family[0]}' 'Noto Sans CJK JP'
expect 'Noto Sans JP:weight=medium' '%{family[0]} %{style[0]}' 'Noto Sans CJK JP Medium'
# No SemiBold in Noto Sans CJK: the next heavier weight, as CSS matching does.
expect 'Noto Sans JP:weight=semibold' '%{family[0]} %{style[0]}' 'Noto Sans CJK JP Bold'

# Japanese text gets Japanese forms, through the design's stacks and the generics.
expect_first 'Chakra Petch:lang=ja' 'Chakra Petch'
expect 'Chakra Petch:lang=ja:charset=76f4' '%{family[0]}' 'Noto Sans CJK JP'
expect 'sans-serif:lang=ja' '%{family[0]}' 'Noto Sans CJK JP'
expect 'sans-serif:lang=ja-jp' '%{family[0]}' 'Noto Sans CJK JP'
expect 'monospace:lang=ja' '%{family[0]}' 'Noto Sans Mono CJK JP'

# Latin text is left alone.
expect 'sans\-serif:lang=en' '%{family[0]}' 'Noto Sans'
expect 'serif:lang=en' '%{family[0]}' 'Noto Serif'
expect 'monospace:lang=en' '%{family[0]}' 'Noto Sans Mono'

# Han characters (76f4, which differs between the forms) tagged with a
# language get its forms; without a tag, Japanese forms.
expect 'sans\-serif:lang=zh-cn:charset=76f4' '%{family[0]}' 'Noto Sans CJK SC'
expect 'sans\-serif:lang=zh-tw:charset=76f4' '%{family[0]}' 'Noto Sans CJK TC'
expect 'sans\-serif:lang=zh-hk:charset=76f4' '%{family[0]}' 'Noto Sans CJK HK'
expect 'serif:lang=zh-cn:charset=76f4' '%{family[0]}' 'Noto Serif CJK SC'
expect 'monospace:lang=ko:charset=76f4' '%{family[0]}' 'Noto Sans Mono CJK KR'
expect 'sans\-serif:lang=ko:charset=76f4' '%{family[0]}' 'Noto Sans CJK KR'
expect 'sans\-serif:lang=en:charset=76f4' '%{family[0]}' 'Noto Sans CJK JP'
expect 'serif:lang=en:charset=76f4' '%{family[0]}' 'Noto Serif CJK JP'
expect 'monospace:lang=en:charset=76f4' '%{family[0]}' 'Noto Sans Mono CJK JP'

# A user's choice of Simplified Chinese forms for untagged text, as Reika's
# settings write it: tagged text keeps its own forms.
mkdir -p "$tmp/user/fontconfig/conf.d"
cat > "$tmp/user/fontconfig/conf.d/50-reika-han.conf" <<CONF
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <match target="pattern">
    <test qual="all" name="lang" compare="not_contains"><string>ja</string></test>
    <test name="family"><string>Noto Sans CJK JP</string></test>
    <edit name="family" mode="assign" binding="same"><string>Noto Sans CJK SC</string></edit>
  </match>
</fontconfig>
CONF
XDG_CONFIG_HOME="$tmp/user"
expect 'sans\-serif:lang=en:charset=76f4' '%{family[0]}' 'Noto Sans CJK SC'
expect 'sans\-serif:lang=ja:charset=76f4' '%{family[0]}' 'Noto Sans CJK JP'
expect 'Noto Sans JP:lang=ja:charset=76f4' '%{family[0]}' 'Noto Sans CJK JP'
expect 'sans\-serif:lang=ko:charset=76f4' '%{family[0]}' 'Noto Sans CJK KR'
expect 'sans\-serif:lang=en' '%{family[0]}' 'Noto Sans'

[ $fail -eq 0 ] && echo "fontconfig: ok ($name, $han)"
exit $fail
