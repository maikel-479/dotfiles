# Rebuilding

All commands run from the flake directory:

```bash
cd ~/.config/system
```

## The three commands

```bash
nix flake check                                # evaluate only — instant, no sudo
nixos-rebuild dry-build --flake .#volundr      # build everything, activate nothing — no sudo
sudo nixos-rebuild switch --flake .#volundr    # build and activate — sudo required
```

Use them in that order. `nix flake check` catches the large majority of
mistakes (typos, undefined variables, bad option names) in seconds.
`dry-build` catches compile failures without touching your live system, so
you are never gambling on activation.

`sudo` is only needed for `switch` and `rollback`, which write to `/boot`,
`/etc` and the system profile. Everything else runs through the Nix daemon as
your own user.

## `--flake .#volundr` is mandatory

`.` means "the flake in this directory". `#volundr` selects the output named
`volundr` from `nixosConfigurations`.

Without `--flake`, `nixos-rebuild` falls back to a legacy code path that looks
for a config at the `nixos-config` entry in `NIX_PATH`. That entry does not
exist here, so you get:

```
error: file 'nixos-config' was not found in the Nix search path
```

This is the most common flake mistake. There is no way to avoid it — the bare
command never looks at your flake.

## Rollback

```bash
sudo nixos-rebuild switch --rollback
```

Because Home Manager is part of the same system generation, this reverts your
dotfiles and nushell config along with the system. This is the main advantage
of the NixOS module over a standalone Home Manager install.

## Updating inputs

```bash
nix flake update              # bump every input
nix flake update nixpkgs      # bump one input
sudo nixos-rebuild switch --flake .#volundr
```

`nixpkgs` follows `nixos-unstable`, which tracks master. `flake.lock` pins
exact revisions, so ordinary rebuilds are reproducible — but `nix flake update`
pulls in whatever master has that day and will occasionally break something.
Roll back if it does.

Commit `flake.lock` after every update.

## Formatting

```bash
nixfmt configuration.nix pkgs.nix home.nix flake.nix modules/*.nix
nixfmt --check configuration.nix                # verify without writing
```

Run `nixfmt` before every commit.

## Flakes only read git-tracked files

A file that is not tracked by git is invisible to `nix flake`. This produces a
confusing error:

```
error: getting status of '.../pkgs.nix': No such file or directory
```

If you create a new file that `flake.nix` or a module imports, `git add` it
before rebuilding. The desktop modules under `modules/` arrived exactly
this way — imported but untracked produces the same confusing error.

## Garbage collection

```bash
nix-collect-garbage
```

Runs automatically weekly, deleting store paths unused for 14 days
(`nix.gc` in `configuration.nix`). Old system generations stay valid for
`--rollback`.

## Looking things up

```bash
nixos-option home-manager.users.maikel    # search NixOS options
nixos-option                              # interactive browser
man configuration.nix
```