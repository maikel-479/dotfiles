# My Nix System 

This is my NixOS configuration, written as a flake.

> **Note**: I'm just learning nix for the first time, right after distro hopping.

## Rebuild

```bash
cd ~/.config/system
sudo nixos-rebuild switch --flake .#volundr
```

That's the fix-it command. What it does, dry-runs, rollback, and updating:
[docs/rebuilding.md](docs/rebuilding.md).

Login shell is bash, nushell is for interactive use —
[docs/shell.md](docs/shell.md) explains why.

## More detail

| | |
|---|---|
| [docs/overview.md](docs/overview.md) | What each file in this repo does |
| [docs/rebuilding.md](docs/rebuilding.md) | Rebuild, dry-run, rollback, updating, formatting |
| [docs/packages.md](docs/packages.md) | Where packages go and why |
| [docs/shell.md](docs/shell.md) | Nushell setup, lockout recovery, why bash aliases didn't work |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Errors you might hit, and what actually fixes them |
