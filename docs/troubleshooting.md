# Troubleshooting

## `undefined variable 'inputs'`

A module referenced `inputs` without declaring it in its argument list:

```
{ pkgs, ... }:            # error
{ pkgs, inputs, ... }:    # correct
```

NixOS filters module arguments by each module's own signature. `specialArgs` in
`flake.nix` puts `inputs` in scope, but only modules that ask for it receive
it. This bit `pkgs.nix` when it used `inputs.zed`.

The same applies to `config`, `pkgs`, `lib` and friends.

## `file 'nixos-config' was not found in the Nix search path`

You ran `nixos-rebuild` without `--flake`. See
[rebuilding.md](rebuilding.md#--flake-volundr-is-mandatory).

## `getting status of '.../somefile.nix': No such file or directory`

Two different causes, both confusing:

**The file is not tracked by git.** Flakes copy only git-tracked files. Run
`git add` on any new file that a module imports.

**The file is imported but does not exist.** This happens after deleting a
file without removing its entry from `imports` in `configuration.nix`. Nix
reports the missing file rather than the bad import.

## `git-lfs filter-process` errors

```
error: could not read greeting from subprocess 'git-lfs filter-process'
error: initialization for subprocess 'git-lfs filter-process' failed
fatal: examples/play_from_disk/change-sophie.wav: smudge filter lfs failed
```

One of Zed's cargo git dependencies (`livekit-rust-sdks`) tracks `.wav` files
via Git LFS. Nix fetches it during **evaluation**, which makes `git` invoke the
LFS smudge filter.

Two requirements:

1. `git-lfs` must be on `PATH` — it is, via `pkgs.nix`
2. the LFS smudge must not actually download anything

For (2), this machine has a no-op global smudge:

```bash
git config --global filter.lfs.smudge "git-lfs smudge --skip -- %f"
```

That leaves the `.wav` files as pointer text. They are example assets under
`examples/play_from_disk/` and are not needed to compile Zed.

Revert with:

```bash
git config --global --unset filter.lfs.smudge
```

## Builds hang or Zed compiles from source

**Check your trust status.** Restricted settings (`substituters`,
`trusted-public-keys`) are ignored for untrusted users. If `maikel` is not in
`nix.settings.trusted-users`, the Zed cache in `flake.nix` is silently dropped
for any non-`sudo` `nix build`:

```
warning: ignoring untrusted substituter 'https://zed.cachix.org',
you are not a trusted user
```

Check with `grep trusted-users /etc/nix/nix.conf`. It should list both `root`
and `maikel`. This only reaches `/etc/nix/nix.conf` after a successful
`switch`.

**The binary cache block.** Nix reads `nixConfig` only from the flake you
invoke, never from its inputs. Zed's flake declares its own cache, and that
declaration is ignored. `flake.nix` repeats it deliberately. Removing that
block means compiling Zed from source — hundreds of Rust crates, many hours.

## Prompts about substituters

```
The following settings require your decision:
- extra-substituters = https://zed.cachix.org
```

Answer `y`. To stop being asked, set:

```nix
nix.settings.accept-flake-config = true;
```

This takes effect after the next `switch`, since it has to reach
`/etc/nix/nix.conf` first.

## Stale flake tree after deleting a file

If `nix flake check` reports a file that you have already deleted, clear the
fetcher cache:

```bash
rm -f ~/.cache/nix/fetcher-cache-v*.sqlite*
rm -rf ~/.cache/nix/eval-cache-v5
```

Do not delete `~/.cache/nix/gitv3` — it holds ~694 MB of fetched repositories
and removing it forces a slow re-fetch.

## Diagnosing anything

```bash
nix flake check          # does it evaluate?
nixos-rebuild dry-build --flake .#volundr
nix eval .#nixosConfigurations.volundr.config.warnings --json   # warnings list
nix build .#nixosConfigurations.volundr.config.system.build.toplevel --dry-run
```

The last one prints the full build plan — how many derivations will be built,
how many fetched. Useful for confirming a change did what you expected before
committing to it.

## Rollback

```bash
sudo nixos-rebuild switch --rollback
```

Reverts system and home config together, since both live in the same
generation.