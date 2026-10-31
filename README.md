# My Nix dotfiles

A Home Manager configuration for **any system that has Nix** — NixOS,
another GNU/Linux distro, or WSL. The NixOS-only system setup (bootloader,
Hyprland/Plasma sessions, NVIDIA, `nixos-rebuild`) lives on the `main`
branch; this `nix` branch is the portable one.

> **Note**: If you're not using NixOS, you can switch to the nix branch, it only requires nix to be installed

## Activate

```bash
cd ~/.config/system
nix run home-manager -- switch --flake .#maikel -b backup
```

`nix run home-manager` uses the Home Manager version pinned in
`flake.lock`, so nothing needs to be installed globally first.
`-b backup` moves existing unmanaged files (e.g. `~/.gtkrc-2.0`, which
Zen rewrites on every run) aside instead of failing on the conflict.

### First install on a fresh machine

1. Install Nix (`sh <(curl -L https://nixos.org/nix/install)`) or with
   your distro's package as a last resort. The multi-user install is
   recommended.
2. Enable flakes globally:
   ```ini
   # ~/.config/nix/nix.conf
   experimental-features = nix-command flakes
   ```
3. Put this repository at `~/.config/system`. The path matters: bash
   aliases and the Zed live links resolve against it.
4. Run the switch command above, then restart the shell.

Every later change is the same two steps: edit, switch. See
[docs/rebuilding.md](docs/rebuilding.md) for dry-runs, rollback, updates.

Bash is the login shell. Nushell is for interactive use.
[docs/shell.md](docs/shell.md) gives the reason.

## What differs from the NixOS branch

| | `main` (NixOS) | `nix` (this branch) |
|---|---|---|
| Flake output | `nixosConfigurations.volundr` | `homeConfigurations.maikel` |
| Activation | `sudo nixos-rebuild switch` | `nix run home-manager -- switch` (no sudo) |
| Packages | `environment.systemPackages` | `home.packages` only |
| Desktop | Plasma + Hyprland + NVIDIA modules | none — DE-agnostic |
| Removed here | — | `nix-ld`, kvantum, Darkly, Hyprland stack, quickshell, `herdr` |

The Hyprland configs (`config/hypr/`) were deleted on this branch too:
they assume a NixOS-wired Wayland session (`/run/current-system/sw`,
`nixos-fake-graphical-session.target`, DRM symlink udev rules). They
remain on `main`.

## Custom packages

The flake defines several custom packages not found in nixpkgs:

| Package | Version | Source | Purpose |
|---|---|---|---|
| `breezex-cursor` | 2.0.1 | [ful1e5/BreezeX_Cursor](https://github.com/ful1e5/BreezeX_Cursor) | Extended KDE cursor theme for Stylix |
| `peano-font` | 1.093 | [corca.app](https://corca.app) | Mathematical typeface (converted from woff2 to TTF) |
| `geist-font` | 1.9.0 | [vercel/geist-font](https://github.com/vercel/geist-font) | Geist font family with all variants |

These packages are used by the Home Manager configuration and built
locally when needed. See `flake.nix` for their definitions.

## More detail

| | |
|---|---|
| [docs/overview.md](docs/overview.md) | What each file in this repo does |
| [docs/rebuilding.md](docs/rebuilding.md) | Switch, build, rollback, update, formatting |
| [docs/packages.md](docs/packages.md) | Where packages go and why |
| [docs/shell.md](docs/shell.md) | Nushell setup, shell recovery, bash aliases |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Errors and their fixes |
