# Rebuild

Run all commands from the flake directory:

```bash
cd ~/.config/system
```

## The three commands

```bash
nix flake check                                     # evaluation only, fast
nix build .#homeConfigurations.maikel.activationPackage   # full build, no activation
nix run home-manager -- switch --flake .#maikel -b backup  # build and activate
```

Use the commands in this order.

1. Run `nix flake check`. It finds most defects (incorrect words,
   undefined variables, incorrect option names) in seconds.
2. Run `nix build` on the activation package. It finds build failures
   and does not touch the live home.
3. Run the switch. It activates the new configuration — as your own
   user, `sudo` never required.

`-b backup` moves existing unmanaged files aside on conflicts. Drop it
once you know the activation is clean, or keep it permanently.

## `--flake .#maikel` is mandatory

`.` selects the flake in this directory. `#maikel` selects the
`maikel` output from `homeConfigurations`.

Without `--flake`, `home-manager` uses the legacy path and fails with
```
error: file 'home-manager/home.nix' was not found in the Nix search path
```
The bare command never reads your flake.

## Rollback

```bash
nix run home-manager -- switch --flake .#maikel --rollback
```

Home Manager keeps one generation per generation, listed by
`nix run home-manager -- generations`. The rollback restores dotfiles
and packages together; there is no system generation here to pair it
with (that pairing is the job of the `main` branch).

## How to update inputs

```bash
nix flake update                    # update all inputs
nix flake update nixpkgs            # update one input
nix run home-manager -- switch --flake .#maikel -b backup
```

`nixpkgs` follows `nixos-unstable`, which tracks the master branch.
`flake.lock` locks exact revisions. Ordinary switches are thus
reproducible. `nix flake update` fetches the current master state.
That state sometimes breaks the build. Roll back in that case.

Commit `flake.lock` after each update.

## Formatting

```bash
nixfmt flake.nix home/home.nix home/home/pkgs.nix home/home/modules/*.nix
nixfmt --check flake.nix            # verification without changes
```

Run `nixfmt` before each commit.

## Flakes read git-tracked files only

A file without git tracking is invisible to `nix flake`. The result
is this error:

```
error: getting status of '.../home/pkgs.nix': No such file or directory
```

If a module imports a new file, run `git add` on that file before a
switch — an imported but untracked file produces the same error.

## Garbage collection

There is no NixOS timer on this branch, so collect by hand:

```bash
nix store gc
```

`nix store gc` never deletes generations. To reclaim user profile
history too:

```bash
nix profile wipe-history --profile $HOME/.local/state/nix/profiles/home-manager
nix store gc
```

## How to find options

```bash
nix eval .#homeConfigurations.maikel.config.home.packages   # value of an option
nix run home-manager -- config | head                        # build the option dump
man home-manager-configuration.nix                           # its documentation
```
