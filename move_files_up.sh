#!/bin/bash

# Check if there is working folder as parameter
if [ -z "$1" ]; then
    echo "Usage: $0 <working folder>"
    exit 1
fi

ROOT="$1"

# Check that folder exists
if [ ! -d "$ROOT" ]; then
    echo "Error: '$ROOT' doesn't exist." >&2
    exit 1
fi


echo "Moving all files to : $TARGET_DIR"
echo

find "$ROOT" -type f | while read -r file; do
    # Target = ROOT + basename of file
    target="$ROOT/$(basename "$file")"

    echo "Moving: $file -> $target"
    mv "$file" "$target"
done

echo
echo "Deleting empty folders..."

# Deleting of the empty sub-folders but not the root folder!
find "$ROOT" -type d -empty ! -path "$ROOT" -delete

echo "DONE :)"
