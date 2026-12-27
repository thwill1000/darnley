#!/usr/bin/env bash

# Generates MMBasic JPEGs and web-optimised WebP images from the shared PNGs.

set -euo pipefail

if [ "$#" -ne 0 ]; then
    echo "Usage: $0" >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/images"
MMBASIC_DIR="$SCRIPT_DIR/../../mmbasic/images"
WEB_DIR="$SCRIPT_DIR/../../web/images"

if [ ! -d "$SRC_DIR" ]; then
    echo "Error: Source directory '$SRC_DIR' does not exist." >&2
    exit 1
fi

mkdir -p "$MMBASIC_DIR" "$WEB_DIR"
shopt -s nullglob

count=0

for src_file in "$SRC_DIR"/*.png; do
    filename="$(basename "$src_file" .png)"

    case "$filename" in
        "END_SCREEN"|"SPLASH_SCREEN")
            MMBASIC_DIMENSIONS="320x320>"
            ;;
        *)
            MMBASIC_DIMENSIONS="240x160!"
            ;;
    esac

    convert "$src_file" -resize "$MMBASIC_DIMENSIONS" "$MMBASIC_DIR/$filename.jpg"
    convert "$src_file" -resize "960x960>" -quality 80 "$WEB_DIR/$filename.webp"

    echo "Converted: $filename.png -> $filename.jpg and $filename.webp"
    count=$((count + 1))
done

if [ "$count" -eq 0 ]; then
    echo "No .png files found in '$SRC_DIR'."
else
    echo "Successfully converted $count image(s) for both editions."
fi
