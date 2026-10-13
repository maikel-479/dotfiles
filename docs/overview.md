# Overview

This document describes each file in this repository.

**`flake.nix`** declares the inputs (nixpkgs, Home Manager, Zed, Zen
Browser, Quickshell). It defines the `volundr` system. It lists the
modules that form the system. A new file must enter this list, or enter
the list of another module. The file must also enter git tracking.
Flakes ignore files without git tracking.

**`configuration.nix`** is the system configuration: bootloader,
networking, audio, user account, fonts, login shell. It imports
`hardware-configuration.nix`, `pkgs.nix`, and the active desktop module
from `modules/`.

**`pkgs.nix`** contains all system-wide packages. It is a separate file
because it uses Zed and Zen Browser from the flake inputs. This use is
possible only if the file declares `inputs` in its own argument list.

**`home.nix`** is the Home Manager configuration: dotfiles and
session variables. It must not contain packages — see
[packages.md](packages.md). Shell configuration lives in
`modules/command/`, with sources in `config/`.

**`modules/desktop/`** contains one file for each desktop session.
`plasma.nix` (SDDM + Plasma 6) is imported and active. `hyprland.nix`
is ready but not imported. Add it to `imports` in `configuration.nix`
to offer both sessions at SDDM login. `gnome.nix` (GDM + GNOME) is
present but not active.

**`modules/zed.nix`** holds the Zed editor setup: the Nix language
servers and formatters that Zed calls, and the managed Zed
configuration files from `config/zed/`.

**`modules/zen-browser.nix`** drives Zen through the zen-browser
flake's Home Manager module. It adopts the existing daily profile
and turns on the Sine engine. Mod IDs come from the Sine store.

**`modules/command/`** holds one file for each shell. `nushell.nix`
manages `config/nushell/` (`config.nu`, `env.nu`). `bash.nix`
manages `config/global/bashrc.sh` as `~/.bashrc`.

**`hardware-configuration.nix`** comes from the installer. Do not change it.

**`flake.lock`** locks the exact version of each input. Commit the file.
Never edit it directly.
