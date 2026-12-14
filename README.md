# reika-fonts

The interface fonts of [Reika DE](https://github.com/ReikaDE) and the
fontconfig rules for Japanese text and Han characters.

## Contents

| Part | Source |
| --- | --- |
| Chakra Petch, 12 static styles (the UI face) | [google/fonts](https://github.com/google/fonts/tree/main/ofl/chakrapetch) at a pinned commit; not in Arch's repositories |
| `fontconfig/reika-japanese.conf`, `fontconfig/reika-han.conf` | This repository |
| IBM Plex Mono and IBM Plex Sans JP | Arch's `ttf-ibm-plex` (a dependency) |
| Noto Sans, Noto Sans CJK JP | Arch's `noto-fonts` and `noto-fonts-cjk` (dependencies) |

The fontconfig rules:

- map `Noto Sans JP` (Google Fonts' name, used in Reika's font stacks) to
  `Noto Sans CJK JP`, which is what Arch ships;
- give text tagged as Japanese (`ja`, `ja-JP`, ...) the Japanese CJK faces.
  Without them, fallback for Han characters picks Noto Sans CJK KR, which
  draws Korean forms.

`reika-han.conf` does the same for Chinese (`zh-CN`, `zh-SG`, `zh-TW`,
`zh-HK`, `zh-MO`) and Korean, and gives Han characters without a language
tag Japanese forms, after the Latin face, so Latin text is unchanged. A
session in Chinese or Korean tags such text with its own language. Reika's
Region & language settings can choose other forms for untagged text: they
write a rule into `~/.config/fontconfig/conf.d` that replaces the Japanese
faces, which is why this rule must come before 50.

## Building

```sh
just build     # download the pinned fonts into build/ and verify their checksums
just test      # font matching with the rules installed (temporary config only)
just package   # Arch package in build/package
```

`packaging/arch/PKGBUILD` is the only place the pinned files and their
checksums are listed; `scripts/fetch.sh` reads them from there.

The package installs the fonts to `/usr/share/fonts/reika` and the rules as
`41-reika-japanese.conf` and `42-reika-han.conf` in
`/usr/share/fontconfig/conf.default`, which pacman's fontconfig hook links
into `/etc/fonts/conf.d`. Elsewhere, `just install` copies them and the
rules have to be enabled by hand.

## License

The fontconfig rules, scripts, and packaging are MIT (`LICENSES/`). Chakra
Petch is under the SIL Open Font License 1.1; its license text is installed
with the fonts.
