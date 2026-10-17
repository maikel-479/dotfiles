# Rebuild

Run all commands from the flake directory:

```bash
cd ~/.config/system
```

## The three commands

```bash
nix flake check                                # evaluation only, fast, no sudo
nixos-rebuild dry-build --flake .#volundr      # full build, no activation, no sudo
sudo nixos-rebuild switch --flake .#volundr    # build and activation, sudo is mandatory
```

Use the commands in this order.

1. Run `nix flake check`. It finds most defects (incorrect words,
   undefined variables, incorrect option names) in seconds.
2. Run `nixos-rebuild dry-build --flake .#volundr`. It finds build
   failures. It does not touch the live system.
3. Run `sudo nixos-rebuild switch --flake .#volundr`. It activates
   the new configuration.

`sudo` is necessary only for `switch` and `rollback`. These commands
write to `/boot`, `/etc`, and the system profile. All other commands
run through the Nix daemon as your own user.

## `--flake .#volundr` is mandatory

`.` selects the flake in this directory. `#volundr` selects the
`volundr` output from `nixosConfigurations`.

Without `--flake`, `nixos-rebuild` uses the legacy path. It searches
for a configuration at the `nixos-config` entry in `NIX_PATH`. That
entry is absent here. The result is this error:

```
error: file 'nixos-config' was not found in the Nix search path
```

This is the most common flake defect. The bare command never reads
your flake.

## Rollback

```bash
sudo nixos-rebuild switch --rollback
```

Home Manager is part of the same system generation. The rollback
thus reverts dotfiles and the nushell configuration with the system.
This common generation is the main advantage of the NixOS module
over a standalone Home Manager installation.

## How to update inputs

```bash
nix flake update              # update all inputs
nix flake update nixpkgs      # update one input
sudo nixos-rebuild switch --flake .#volundr
```

`nixpkgs` follows `nixos-unstable`, which tracks the master branch.
`flake.lock` locks exact revisions. Ordinary rebuilds are thus
reproducible. `nix flake update` fetches the current master state.
That state sometimes breaks the build. Roll back in that case.

Commit `flake.lock` after each update.

## Formatting

```bash
nixfmt configuration.nix pkgs.nix home.nix flake.nix modules/*.nix modules/desktop/*.nix
nixfmt --check configuration.nix                # verification without changes
```

Run `nixfmt` before each commit.

## Flakes read git-tracked files only

A file without git tracking is invisible to `nix flake`. The result
is this error:

```
error: getting status of '.../pkgs.nix': No such file or directory
```

If a module imports a new file, run `git add` on that file before
a rebuild. The desktop modules in `modules/` arrived exactly this
way. An imported but untracked file produces the same error.

## Garbage collection

```bash
nix store gc
```

Collection is automatic each week. It deletes store paths that are
unused for 14 days (`nix.gc` in `configuration.nix`). Old system
generations stay valid for `--rollback`.

`nix store gc` never deletes generations. To mimic the old
`nix-collect-garbage -d`, wipe history first, then collect:

```bash
nix profile wipe-history                                        # user profile
sudo nix profile wipe-history --profile /nix/var/nix/profiles/system  # system generations
nix store gc
```

## How to find options

```bash
nix eval .#nixosConfigurations.volundr.config.home-manager.users.maikel  # value of an option
nix eval .#nixosConfigurations.volundr.options.services.pipewire.enable.description  # its documentation
man configuration.nix
```
