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

## `git-lfs` errors

```
Downloading examples/play_from_disk/change-sophie.wav (570 KB)
Error downloading object: ... Smudge error ...
error: external filter 'git-lfs filter-process' failed
fatal: examples/play_from_disk/change-sophie.wav: smudge filter lfs failed
```

One of Zed's cargo git dependencies (`livekit-rust-sdks`) tracks `.wav` files
via Git LFS. Nix fetches it during **evaluation**, which makes `git` invoke the
LFS smudge filter.

Two requirements:

1. `git-lfs` must be on `PATH` — it is, via `pkgs.nix`
2. the LFS smudge must not actually download anything

For (2), `configuration.nix` sets:

```nix
environment.variables.GIT_LFS_SKIP_SMUDGE = "1";
```

The `.wav` files are example assets under `examples/play_from_disk/` and are
not needed to compile Zed, so skipping the download is safe.

**Why an environment variable and not `~/.gitconfig`.** Nix's git fetcher runs
in a sanitised environment and does not read your global git config. Setting
`git config --global filter.lfs.smudge "git-lfs smudge --skip -- %f"` has no
effect here — it appears to work only because the fetch is already cached, and
the failure reappears once the cache is cleared.

If you hit this error, the environment variable has not taken effect yet. It
reaches `/etc/set-environment` only after a successful switch, so for the very
first rebuild run:

```bash
GIT_LFS_SKIP_SMUDGE=1 sudo nixos-rebuild switch --flake .#volundr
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
Do you want to allow configuration settings to be applied?
(yes for now/Allow always/no/No to all)
```

The accepted options are the **full words** or their numbers — `1`–`4`.
Typing `y` does not select anything, which is why the prompt reappears on the
next command.

Choose **`Allow always`** (option `2`). "yes for now" only lasts for that one
command, so you will be asked again every time.

Two further settings stop this entirely:

```nix
nix.settings.accept-flake-config = true;      # stop prompting
nix.settings.trusted-users = [ "maikel" ];     # permit restricted settings
```

Both are set in `configuration.nix` and are live — verify with:

```bash
grep -E "accept-flake-config|trusted-users" /etc/nix/nix.conf
```

`trusted-users` concatenates with its `[ "root" ]` default, so list only the
extra users. Writing `[ "root" "maikel" ]` produces `root root maikel`.

Note that `trusted-users` grants the ability to set restricted settings,
including substituting store paths. Adding a user is close to granting root —
fine for your own account on a single-user machine, worth thinking twice
before adding anyone else.

Both settings reach `/etc/nix/nix.conf` only after a successful `switch`. On a
fresh install you will still see the prompt until then.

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