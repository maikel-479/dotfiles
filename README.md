# My Nix System 

This is my NixOS configuration. It is written as a flake.

> **Note**: If you're not using NixOS, you can switch to the nix branch, it only requires nix to be installed

## Rebuild

```bash
cd ~/.config/system
sudo nixos-rebuild switch --flake .#volundr
```

This command builds the configuration and activates it. For dry-runs,
rollback, and updates, read [docs/rebuilding.md](docs/rebuilding.md).

Bash is the login shell. Nushell is for interactive use.
[docs/shell.md](docs/shell.md) gives the reason.

## More detail

| | |
|---|---|
| [docs/overview.md](docs/overview.md) | What each file in this repo does |
| [docs/rebuilding.md](docs/rebuilding.md) | Rebuild, dry-run, rollback, update, formatting |
| [docs/packages.md](docs/packages.md) | Where packages go and why |
| [docs/shell.md](docs/shell.md) | Nushell setup, shell recovery, bash aliases |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Errors and their fixes |
