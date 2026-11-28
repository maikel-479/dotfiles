# My Nix System

This is my NixOS configuration. It is written as a flake.

> **Note**: If you're not using NixOS, you can switch to the `nix` branch;
> it only requires Nix to be installed.

Configuration files are deliberately comment-free. Rationale, disabled
templates, and design decisions live in `docs/` — start there rather than
in the source files.

## Rebuild

```bash
cd ~/.config/system
nix flake check                              # evaluate first, no sudo
sudo nixos-rebuild switch --flake .#volundr  # build and activate
```

`--flake .#volundr` is required: `.` is this flake and `#volundr` is the
system output. Dry-runs, rollback, updates, and formatting are in
[docs/rebuilding.md](docs/rebuilding.md).

Bash is the login shell; Nushell is for interactive use — see
[docs/shell.md](docs/shell.md).

## Documentation

### Start here

| Docs | Description |
|---|---|
| [docs/overview.md](docs/overview.md) | What each file in this repo does |
| [docs/rebuilding.md](docs/rebuilding.md) | Rebuild, dry-run, rollback, update, formatting |
| [docs/packages.md](docs/packages.md) | Where packages go and why |
| [docs/shell.md](docs/shell.md) | Nushell, Starship, shell recovery, bash aliases |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Errors and their fixes |

### System

| Docs | Description |
|---|---|
| [docs/system/flake.md](docs/system/flake.md) | Inputs, binary caches, outputs |
| [docs/system/configuration.md](docs/system/configuration.md) | Boot, network, locale, users, Nix tuning |
| [docs/system/home.md](docs/system/home.md) | Home Manager, dotfiles, live links |
| [docs/system/desktop.md](docs/system/desktop.md) | Plasma, Hyprland, Noctalia/Umbriel, theming, fonts |
| [docs/system/nvidia.md](docs/system/nvidia.md) | iGPU + dGPU PRIME offload |
| [docs/system/apps.md](docs/system/apps.md) | Zed, Zen Browser, Nushell, Bash wiring |
| [docs/system/dev.md](docs/system/dev.md) | Per-project direnv/devenv environments |

### Editors and desktop config

| Docs | Description |
|---|---|
| [docs/zed/settings.md](docs/zed/settings.md) | Zed settings keys |
| [docs/zed/keymap.md](docs/zed/keymap.md) | Zed bindings and leader chords |
| [docs/zed/extensions.md](docs/zed/extensions.md) | Installing extensions, WASI SDK fix |
| [docs/hypr/overview.md](docs/hypr/overview.md) | Hyprland Lua config map |
| [docs/hypr/bindings.md](docs/hypr/bindings.md) | Keybindings |
| [docs/hypr/look.md](docs/hypr/look.md) | Appearance and animations |
| [docs/hypr/rules.md](docs/hypr/rules.md) | Window and workspace rules |
| [docs/hypr/env.md](docs/hypr/env.md) | Environment variables |
| [docs/hypr/input.md](docs/hypr/input.md) | Input, permissions, autostart |
