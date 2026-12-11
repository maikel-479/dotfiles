# Overview

This document describes each file in this repository. Code files carry
only a one-line pointer (e.g. `# See docs/system/apps.md`); rationale
lives in the pages below.

This `nix` branch contains no NixOS configuration: `configuration.nix`,
`hardware-configuration.nix`, and the desktop modules of the `main`
branch do not exist here. The flake output is
`homeConfigurations.maikel` — Home Manager only, for any system with
Nix.

## Flake

| File | Docs |
|---|---|
| `flake.nix` | inputs, Zed cache, the single `homeConfigurations.maikel` output |
| `home/home.nix` | [system/apps.md](system/apps.md): dotfiles, session variables, live links |
| `home/pkgs.nix` | [packages.md](packages.md): the full `home.packages` list and the NixOS-only removals |
| `home/modules/stylix.nix` | [packages.md](packages.md): the monochrome base16 scheme, fonts, cursor (Home Manager stylix module) |
| `home/modules/dev.nix` | [system/dev.md](system/dev.md): per-project dev shells — direnv, nix-direnv, devenv, TLA+ tooling |
| `home/modules/zed.nix`, `home/modules/zen-browser.nix`, `config/nushell/`, `config/bash/` | [system/apps.md](system/apps.md) |

## Zed (`docs/zed/`)

`home/modules/zed.nix` holds the Nix language servers and the live-linked
`config/zed/` files. [zed/settings.md](zed/settings.md) documents every
`settings.json` key (fonts, theme, vim, predictions, agent ACP, proxy).
[zed/keymap.md](zed/keymap.md) documents every `keymap.json` section
(`, ` leader, `u` prefix, docks, git panel).
[zed/extensions.md](zed/extensions.md) covers dev-extension installs and
the fix for the WASI SDK grammar build failing on `libtinfo.so.6`.

## Condensed version

**`flake.nix`** declares the inputs (nixpkgs, Home Manager, Stylix,
Zen Browser, Helium, Toofan, Rex, Zed). It defines the single
`homeConfigurations.maikel` output — `home-manager.lib.homeManagerConfiguration`
with the rex and zen-browser Home Manager modules and `./home/home.nix`. A
new file must enter this import list, or the list of another module.
The file must also enter git tracking; flakes ignore untracked files.

**`home/pkgs.nix`** contains `home.packages`. It is a separate file because
it uses Zed and Toofan from the flake inputs; declaring `inputs` in its
argument list makes that possible.

**`home/home.nix`** is the Home Manager user module: username, dotfiles and
session variables. It imports the other modules — on this branch there
is no `configuration.nix` to do the importing. Shell dotfiles
(`config/bash/bashrc`) are wired directly here, with sources in
`config/`.

**`home/modules/zed.nix`** holds the Zed editor setup: the Nix language
servers and formatters that Zed calls, and the managed Zed
configuration files from `config/zed/`, live-linked out of the store.

**`home/modules/zen-browser.nix`** drives Zen through the zen-browser
flake's Home Manager module. It adopts the existing daily profile and
turns on the Sine engine. Mod IDs come from the Sine store.

**`home/modules/stylix.nix`** is the theming root: a monochrome base16
scheme, fonts, and cursor, applied to every Home Manager target. The
cursor is `Bibata_Ghost` (24px, from `bibata-cursors-translucent`),
terminal opacity is 0.75, and the font slots are Source Serif (serif),
Geist Sans (sans), Paper Mono (monospace), and Noto Emoji. The Geist
font package comes from the overlay in `flake.nix`.

**`home/modules/dev.nix`** enables `direnv` with `nix-direnv`, so each
project's own `flake.nix` / `devenv.nix` loads on `cd`, and installs
`devenv`, `jdk21`, and `tlaplus`. No language runtime goes in the
profile — projects pin their own. See [system/dev.md](system/dev.md).

**`flake.lock`** locks the exact version of each input. Commit the file.
Never edit it directly.
