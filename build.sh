#!/bin/sh
# SPDX-FileCopyrightText: 2026 diegodev9 (original author)
# SPDX-FileCopyrightText: 2026 Leonides2
# SPDX-License-Identifier: GPL-3.0-or-later
# Build the publishable packages into dist/.
set -e
cd "$(dirname "$0")"

VERSION=1.2.0
ID=io.github.leonides2.gpumode

# Translations
for po in po/*.po; do
    [ -e "$po" ] || continue
    lang=$(basename "$po" .po)
    out="pkg/$ID/contents/locale/$lang/LC_MESSAGES"
    mkdir -p "$out"
    msgfmt -o "$out/plasma_applet_$ID.mo" "$po"
done

chmod 755 pkg/$ID/contents/scripts/*.sh

rm -f "dist/gpumode-$VERSION.tar.gz" "dist/gpumode-$VERSION.plasmoid"
tar -C "pkg/$ID" -czf "dist/gpumode-$VERSION.tar.gz" .
(cd "pkg/$ID" && zip -qr "../../dist/gpumode-$VERSION.plasmoid" .)

echo "built:"
ls -l dist/
