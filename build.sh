#!/bin/sh
# Builds the sample spreads into build/: one PDF at the book's size for
# reading, and one with bleed, the interior file KDP wants.
set -eu
cd "$(dirname "$0")"
mkdir -p build
for source in guide/wheel-art.typ internals/system-calls.typ; do
    name=$(basename "$source" .typ)
    for bleed in no yes; do
        suffix=$([ "$bleed" = yes ] && echo -print || true)
        typst compile --root . --font-path shared/fonts --ignore-system-fonts \
            --ignore-embedded-fonts --input "bleed=$bleed" \
            "$source" "build/$name$suffix.pdf"
        echo "build/$name$suffix.pdf"
    done
done
