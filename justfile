# SPDX-FileCopyrightText: 2026 ReikaDE contributors
# SPDX-License-Identifier: MIT

prefix := env("PREFIX", "/usr/local")
destdir := env("DESTDIR", "")

default:
    @just --list

# Downloads and verifies the pinned fonts into build/.
build:
    scripts/fetch.sh

# Font matching with the rules installed as the package installs them (no system changes).
test: build
    tests/fontconfig.sh

# Builds the Arch package into build/package (makepkg, no root; runtime dependencies are not needed to build).
package:
    mkdir -p build/package
    cd packaging/arch && PKGDEST="{{justfile_directory()}}/build/package" \
        SRCDEST="{{justfile_directory()}}/build/sources" BUILDDIR="{{justfile_directory()}}/build/makepkg" \
        makepkg --force --cleanbuild --nodeps
    rm -rf packaging/arch/pkg packaging/arch/src

lint:
    reuse lint
    shellcheck -x scripts/*.sh tests/*.sh

# For distributions without a package: fonts and rules into $DESTDIR$PREFIX.
# Enable the rules by linking them into /etc/fonts/conf.d.
install: build
    install -Dm644 -t "{{destdir}}{{prefix}}/share/fonts/reika" build/fonts/*.ttf
    install -Dm644 fontconfig/reika-japanese.conf \
        "{{destdir}}{{prefix}}/share/fontconfig/conf.avail/$(sed -n 's/^_conf=//p' packaging/arch/PKGBUILD)"
    install -Dm644 fontconfig/reika-han.conf \
        "{{destdir}}{{prefix}}/share/fontconfig/conf.avail/$(sed -n 's/^_han_conf=//p' packaging/arch/PKGBUILD)"
