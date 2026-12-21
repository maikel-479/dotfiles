# Overview

This document describes each file in this repository. Code files are
deliberately comment-free; rationale and cross-references live in the
pages below.

## System (`docs/system/`)

| File | Docs |
|---|---|
| `flake.nix` | [system/flake.md](system/flake.md): inputs, Zed cache, outputs |
| `configuration.nix` | [system/configuration.md](system/configuration.md): boot, network, locale, shells, Nix tuning |
| `home.nix` | [system/home.md](system/home.md): live-linked dotfiles, session vars |
| `modules/desktop/nvidia.nix` | [system/nvidia.md](system/nvidia.md): RTX 5050 + iGPU, PRIME offload |
| `modules/desktop/hyprland.nix`, `plasma.nix`, `noctalia.nix`, `secrets.nix`, `gnome.nix`, `modules/stylix.nix` | [system/desktop.md](system/desktop.md) |
| `modules/dev.nix` | [system/dev.md](system/dev.md): per-project dev shells — direnv, nix-direnv, devenv |
| `modules/zed.nix`, `modules/zen-browser.nix`, `modules/crush.nix`, `config/nushell/`, `config/global/` | [system/apps.md](system/apps.md) |

## Zed (`docs/zed/`)

`modules/zed.nix` holds the Nix language servers and the live-linked
`config/zed/` files. [zed/settings.md](zed/settings.md) documents every
`settings.json` key (fonts, theme, vim, predictions, agent ACP, proxy).
[zed/keymap.md](zed/keymap.md) documents every `keymap.json` section
(`, ` leader, `u` prefix, docks, git panel).
[zed/extensions.md](zed/extensions.md) covers dev-extension installs and the
NixOS fix for the WASI SDK grammar build failing on `libtinfo.so.6`.

## Hyprland (`docs/hypr/`)

Live-linked `config/hypr/` (no rebuild; see [system/home.md](system/home.md)).
[hypr/overview.md](hypr/overview.md) maps the seven modules;
[hypr/bindings.md](hypr/bindings.md), [hypr/look.md](hypr/look.md),
[hypr/rules.md](hypr/rules.md), [hypr/env.md](hypr/env.md),
[hypr/input.md](hypr/input.md) cover binds, theme, rules, env, input.

## Legacy short versions

**`flake.nix`** declares the inputs (nixpkgs, Home Manager, Stylix,
Zed, Zen Browser, Quickshell, Darkly, Toofan, Noctalia, Umbriel,
Chaotic Nyx). It defines the `volundr` system. It lists the modules
that form the system, including Chaotic's cache/overlay/registry
modules. A new file must enter this list, or enter the list of
another module. The file must also enter git tracking. Flakes ignore
files without git tracking.

**`configuration.nix`** is the system configuration: bootloader,
networking, audio, user account, fonts, login shell. It imports
`hardware-configuration.nix`, `pkgs.nix`, and the active desktop module
from `modules/`.

**`pkgs.nix`** contains all system-wide packages. It is a separate file
because it uses Zed and Zen Browser from the flake inputs. This use is
possible only if the file declares `inputs` in its own argument list.

**`home.nix`** is the Home Manager configuration: live-linked dotfiles
(`mkOutOfStoreSymlink`) and session variables. It must not contain
packages — see [packages.md](packages.md). Shell dotfiles
(`config/nushell/`, `config/global/bashrc`) are wired directly here,
with sources in `config/`.

**`modules/desktop/`** contains one file for each desktop session.
`plasma.nix` (Plasma 6), `hyprland.nix` (Hyprland), and `noctalia.nix`
(SDDM + Noctalia shell + Umbriel compositor) are all imported and
active. `gnome.nix` (GDM + GNOME) is present but not active.

**`modules/zed.nix`** holds the Zed editor setup: the Nix language
servers and formatters that Zed calls, and the managed Zed
configuration files from `config/zed/`.

**`modules/zen-browser.nix`** drives Zen through the zen-browser
flake's Home Manager module. It adopts the existing daily profile
and turns on the Sine engine. Mod IDs come from the Sine store.

**`modules/dev.nix`** enables `direnv` with `nix-direnv`, so each
project's own `flake.nix` / `devenv.nix` loads on `cd`, and installs
`devenv` for the user. No language runtime goes in the system
profile — projects pin their own. See
[system/dev.md](system/dev.md).

**`modules/crush.nix`** enables the Crush coding agent through Charm's
NixOS module and keeps its provider settings in `/etc/crush/crush.json`.
The package comes from the `charmbracelet` flake input. See
[system/apps.md](system/apps.md).

**`hardware-configuration.nix`** comes from the installer. Do not change it.

**`flake.lock`** locks the exact version of each input. Commit the file.
Never edit it directly.
