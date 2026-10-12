# Overview

What each file in this repo does.

**`flake.nix`** names the inputs (nixpkgs, Home Manager, Zed, Zen Browser,
Quickshell), defines the `volundr` system, and lists the modules that make
it up. A new file must be wired in here or from another module, and
`git add`-ed — flakes ignore untracked files.

**`configuration.nix`** is the system itself: bootloader, networking,
audio, user account, fonts, login shell. It imports
`hardware-configuration.nix`, `pkgs.nix`, and the active desktop module
from `modules/`.

**`pkgs.nix`** holds every system-wide package. It lives in its own file
because it needs Zed and Zen Browser from the flake inputs, which only
works if the file declares `inputs` in its own argument list.

**`home.nix`** is Home Manager's half: dotfiles, session variables,
nushell config. Deliberately *not* where packages live — see
[packages.md](packages.md).

**`modules/`** holds one file per desktop environment. `plasma.nix`
(SDDM + Plasma 6) is imported and active. `hyprland.nix` is ready but not
imported — add it to `imports` in `configuration.nix` and SDDM offers both
sessions at login. `gnome.nix` (GDM + GNOME) exists but is not enabled.

**`hardware-configuration.nix`** was written by the installer. Don't edit it.

**`flake.lock`** pins exact versions of every input. Commit it, never edit it.
