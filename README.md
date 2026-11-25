# reika-fonts

The interface fonts of [Reika DE](https://github.com/ReikaDE) and the
fontconfig rules for Japanese text.

## Contents

| Part | Source |
| --- | --- |
| Chakra Petch, 12 static styles (the UI face) | [google/fonts](https://github.com/google/fonts/tree/main/ofl/chakrapetch) at a pinned commit; not in Arch's repositories |
| `fontconfig/reika-japanese.conf` | This repository |
| IBM Plex Mono and IBM Plex Sans JP | Arch's `ttf-ibm-plex` (a dependency) |
| Noto Sans, Noto Sans CJK JP | Arch's `noto-fonts` and `noto-fonts-cjk` (dependencies) |

The fontconfig rules:

- map `Noto Sans JP` (Google Fonts' name, used in Reika's font stacks) to
  `Noto Sans CJK JP`, which is what Arch ships;
- give text tagged as Japanese (`ja`, `ja-JP`, ...) the Japanese CJK faces.
  Without them, fallback for Han characters picks Noto Sans CJK KR, which
  draws Korean forms.

Text without a language tag is left to the system's defaults.

## Building

```sh
just build     # download the pinned fonts into build/ and verify their checksums
just test      # font matching with the rules installed (temporary config only)
just package   # Arch package in build/package
```

`packaging/arch/PKGBUILD` is the only place the pinned files and their
checksums are listed; `scripts/fetch.sh` reads them from there.

The package installs the fonts to `/usr/share/fonts/reika` and the rules as
`/usr/share/fontconfig/conf.default/41-reika-japanese.conf`, which pacman's
fontconfig hook links into `/etc/fonts/conf.d`. Elsewhere, `just install`
copies both and the rule has to be enabled by hand.

## License

The fontconfig rules, scripts, and packaging are MIT (`LICENSES/`). Chakra
Petch is under the SIL Open Font License 1.1; its license text is installed
with the fonts.
