<h1 align="center">VSCodium Microsoft marketplace</h1>

This script makes VSCodium install extensions from the Microsoft Visual Studio Code marketplace instead of Open VSX.
Use it for extensions that Open VSX does not publish, for example the Microsoft C++ extension or Pylance.

## Usage

```sh
sh install.sh
```

For the Flatpak version of VSCodium:

```sh
sh install.sh --flatpak
```

Then restart VSCodium.

## How it works

VSCodium reads `product.json` from its user configuration folder and uses it over the `product.json` of the application.
The script sets `extensionsGallery` in `~/.config/VSCodium/product.json` and keeps the other keys of the file.
It sets every gallery address, including `latestUrlTemplate` and `controlUrl`, so no request goes to Open VSX.
The extension control list is the one that Visual Studio Code uses.

If the existing file is not a valid JSON object, the script stops and does not change it.
If another tool manages this file, for example a dotfiles manager, set the same value there: that tool overwrites changes made by the script.

- It needs no root access.
- The file survives VSCodium updates. An update replaces `/usr/share/codium/resources/app/product.json`, so a change to that file is lost.

To go back to Open VSX, delete `extensionsGallery` from `~/.config/VSCodium/product.json`, or delete the file.

## Requirements

- `python3`, to merge the configuration with an existing file.
