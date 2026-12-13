#!/bin/sh
# Points VSCodium at the Microsoft extension marketplace.
#
# VSCodium reads product.json from its user configuration folder and uses it
# over the product.json of the application. This file survives VSCodium
# updates, and writing it needs no root access.
#
# Usage: sh install.sh            (Debian, RPM, AppImage and tar.gz VSCodium)
#        sh install.sh --flatpak  (Flatpak VSCodium, com.vscodium.codium)
set -eu

configuration="${XDG_CONFIG_HOME:-$HOME/.config}/VSCodium"
if [ "${1:-}" = "--flatpak" ]; then
    configuration="$HOME/.var/app/com.vscodium.codium/config/VSCodium"
fi
file="$configuration/product.json"

mkdir -p "$configuration"

# Merge the gallery into an existing file, so its other keys stay.
python3 - "$file" <<'PYTHON'
import json
import os
import sys

path = sys.argv[1]
product = {}
if os.path.exists(path) and os.path.getsize(path) > 0:
    with open(path, encoding="utf-8") as stream:
        product = json.load(stream)

product["extensionsGallery"] = {
    "serviceUrl": "https://marketplace.visualstudio.com/_apis/public/gallery",
    "itemUrl": "https://marketplace.visualstudio.com/items",
    "cacheUrl": "https://vscode.blob.core.windows.net/gallery/index",
    "controlUrl": "",
    "recommendationsUrl": "",
}

with open(path, "w", encoding="utf-8") as stream:
    json.dump(product, stream, indent=2)
    stream.write("\n")
PYTHON

echo "Wrote $file. Restart VSCodium."
