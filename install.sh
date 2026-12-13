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
if [ "$#" -gt 1 ]; then
    echo "Too many arguments. Usage: sh install.sh [--flatpak]" >&2
    exit 2
fi
case "${1:-}" in
    "") ;;
    --flatpak) configuration="$HOME/.var/app/com.vscodium.codium/config/VSCodium" ;;
    *) echo "Unknown option: $1. Usage: sh install.sh [--flatpak]" >&2; exit 2 ;;
esac
file="$configuration/product.json"

mkdir -p "$configuration"

# Merge the gallery into an existing file, so its other keys stay.
python3 - "$file" <<'PYTHON'
import json
import os
import sys
import tempfile

path = sys.argv[1]
product = {}
if os.path.exists(path):
    with open(path, encoding="utf-8") as stream:
        content = stream.read()
    if content.strip():
        try:
            product = json.loads(content)
        except json.JSONDecodeError as error:
            sys.exit(f"{path} is not valid JSON ({error}). Fix or delete it, then run the script again.")
        if not isinstance(product, dict):
            sys.exit(f"{path} does not contain a JSON object. Fix or delete it, then run the script again.")

# Every address that VSCodium uses to find, download and check extensions.
product["extensionsGallery"] = {
    "serviceUrl": "https://marketplace.visualstudio.com/_apis/public/gallery",
    "itemUrl": "https://marketplace.visualstudio.com/items",
    "latestUrlTemplate": "https://marketplace.visualstudio.com/_apis/public/gallery/vscode/{publisher}/{name}/latest",
    "cacheUrl": "https://vscode.blob.core.windows.net/gallery/index",
    "controlUrl": "https://main.vscode-cdn.net/extensions/marketplace.json",
    "recommendationsUrl": "",
}

# Write a temporary file, then replace: an interruption never leaves a partial file.
directory = os.path.dirname(path)
descriptor, temporary = tempfile.mkstemp(dir=directory, prefix=".product.", suffix=".json")
try:
    with os.fdopen(descriptor, "w", encoding="utf-8") as stream:
        json.dump(product, stream, indent=2)
        stream.write("\n")
    os.replace(temporary, path)
except BaseException:
    os.unlink(temporary)
    raise
PYTHON

echo "Wrote $file. Restart VSCodium."
