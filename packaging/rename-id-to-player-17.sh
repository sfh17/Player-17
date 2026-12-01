#!/bin/sh
# One-time: the app ID becomes io.github.sfh17.Player-17 (the same as the GitHub repository,
# as Flathub wants). Renames the files and the names inside them.
# Run it once from the project folder:
#     sh packaging/rename-id-to-player-17.sh ~/Desktop/flathub-submit
# (the argument is the folder with the Flathub manifest; it is optional)
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
TOP=$(cd "$HERE/.." && pwd)
SUBMIT="$1"
# The new ID is kept aside first, so running this twice changes nothing.
FIX='s/io\.github\.sfh17\.Player-17/@@P17@@/g; s/io\.github\.sfh17\.Player/io.github.sfh17.Player-17/g; s/@@P17@@/io.github.sfh17.Player-17/g'

fix_names() {   # rename files whose name holds the old ID
    find "$1" -name 'io.github.sfh17.Player*' ! -name 'io.github.sfh17.Player-17*' | while read -r old; do
        new=$(dirname "$old")/$(basename "$old" | sed "s/^io\.github\.sfh17\.Player/io.github.sfh17.Player-17/")
        mv "$old" "$new"
        echo "  renamed: $(basename "$old")  ->  $(basename "$new")"
    done
}

fix_text() {    # the old ID inside text files
    for f in "$@"; do
        [ -f "$f" ] || continue
        sed -i "$FIX" "$f"
    done
}

echo "Project: $TOP"
fix_names "$TOP/data"
fix_names "$TOP/packaging/flatpak"
fix_text "$TOP"/data/*.desktop "$TOP"/data/*.xml "$TOP/packaging/deb/build-deb.sh" "$TOP"/packaging/flatpak/*.yml

if [ -n "$SUBMIT" ] && [ -d "$SUBMIT" ]; then
    echo "Flathub folder: $SUBMIT"
    fix_names "$SUBMIT"
    fix_text "$SUBMIT"/*.yml
fi

echo
LEFT=$(grep -rIl -e "io\.github\.sfh17\.Player\([^-]\|$\)" -e "io\.github\.sfh17\.Player-[^1]" "$TOP/data" "$TOP/packaging" ${SUBMIT:+"$SUBMIT"} 2>/dev/null | grep -v -e rename- -e "\.py$" || true)
if [ -n "$LEFT" ]; then
    echo "The old ID is still in:"
    echo "$LEFT"
else
    echo "Done: everything says io.github.sfh17.Player-17."
fi
