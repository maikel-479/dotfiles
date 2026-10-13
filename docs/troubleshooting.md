# Troubleshooting

## Home Manager refuses files: `would be clobbered`

Home Manager never overwrites a file that it did not create. The
activation fails and names each file:

```
Existing file '/home/maikel/.bashrc' would be clobbered
```

This occurs on the first switch after a file enters management. The
system generation still activates. Only the Home Manager files stay
unchanged.

`flake.nix` sets `home-manager.backupFileExtension = "backup"`. The
next activation moves each existing file to `*.backup` and links the
managed copy. Delete the `*.backup` files after verification.

## `undefined variable 'inputs'`

A module uses `inputs` but does not declare it in its argument list:

```
{ pkgs, ... }:            # error
{ pkgs, inputs, ... }:    # correct
```

NixOS filters module arguments through each module's own signature.
`specialArgs` in `flake.nix` provides `inputs`, but only modules that
request it receive it. This defect once affected `pkgs.nix` when it
used `inputs.zed`.

The same rule applies to `config`, `pkgs`, `lib`, and other arguments.

## `file 'nixos-config' was not found in the Nix search path`

The command ran without `--flake`. See
[rebuilding.md](rebuilding.md#--flake-volundr-is-mandatory).

## `getting status of '.../somefile.nix': No such file or directory`

Two different causes produce this error.

**The file has no git tracking.** Flakes copy tracked files only. Run
`git add` on each new file that a module imports.

**The file is imported but absent.** This follows deletion of a file
without removal of its entry from `imports` in `configuration.nix`.
Nix reports the missing file, not the defective import.

## `git-lfs` errors

```
Downloading examples/play_from_disk/change-sophie.wav (570 KB)
Error downloading object: ... Smudge error ...
error: external filter 'git-lfs filter-process' failed
fatal: examples/play_from_disk/change-sophie.wav: smudge filter lfs failed
```

One of Zed's cargo git dependencies (`livekit-rust-sdks`) stores
`.wav` files through Git LFS. Nix fetches that dependency during
**evaluation**. The fetch makes `git` call the LFS smudge filter.

Two conditions must hold:

1. `git-lfs` must be on `PATH` — it is, through `pkgs.nix`.
2. The LFS smudge must download nothing.

For the second condition, `configuration.nix` sets:

```nix
environment.variables.GIT_LFS_SKIP_SMUDGE = "1";
```

The `.wav` files are example assets in `examples/play_from_disk/`.
Zed does not need them for compilation. It is safe to skip the
download.

**Use an environment variable, not `~/.gitconfig`.** The git fetcher
of Nix runs in a restricted environment. It does not read the global
git configuration. A global smudge setting has no effect here. It
seems to work only because the fetch is already cached. The failure
returns after the cache is cleared.

If this error occurs, the environment variable is not active yet. It
reaches `/etc/set-environment` only after a successful switch. For
the first rebuild, run:

```bash
GIT_LFS_SKIP_SMUDGE=1 sudo nixos-rebuild switch --flake .#volundr
```

## Builds stall, or Zed compiles from source

**Check the trust status.** Nix ignores restricted settings
(`substituters`, `trusted-public-keys`) for users without trust. If
`maikel` is absent from `nix.settings.trusted-users`, the Zed cache
from `flake.nix` has no effect for each non-`sudo` `nix build`:

```
warning: ignoring untrusted substituter 'https://zed.cachix.org',
you are not a trusted user
```

Check the active file with `grep trusted-users /etc/nix/nix.conf`.
It must list `root` and `maikel`. This file changes only after a
successful `switch`.

**The binary cache block.** Nix reads `nixConfig` from the invoked
flake only, never from its inputs. The flake of Zed declares its own
cache, and Nix ignores that declaration. `flake.nix` repeats it for
this reason. If you remove that block, Nix compiles Zed from source:
hundreds of Rust crates, many hours.

## Prompts about substituters

```
The following settings require your decision:
- extra-substituters = https://zed.cachix.org
Do you want to allow configuration settings to be applied?
(yes for now/Allow always/no/No to all)
```

The accepted answers are the **full words** or their numbers —
`1`–`4`. The input `y` selects nothing. That is why the prompt
returns at the next command.

Select **`Allow always`** (option `2`). The answer "yes for now"
lasts for one command only. The prompt then returns each time.

Two more settings stop the prompt completely:

```nix
nix.settings.accept-flake-config = true;      # no more prompts
nix.settings.trusted-users = [ "maikel" ];     # permit restricted settings
```

`configuration.nix` sets both. Both are active — verify them with:

```bash
grep -E "accept-flake-config|trusted-users" /etc/nix/nix.conf
```

`trusted-users` joins its `[ "root" ]` default. List the additional
users only. The entry `[ "root" "maikel" ]` produces
`root root maikel`.

Note that `trusted-users` grants the use of restricted settings,
with substitution of store paths. An entry is close to root access.
It is correct for your own account on a single-user machine.
Consider each additional entry with care.

Both settings reach `/etc/nix/nix.conf` only after a successful
`switch`. On a new installation, the prompt stays until then.

## Flake cache after deletion of a file

If `nix flake check` reports a file that is already deleted, clear
the fetcher cache:

```bash
rm -f ~/.cache/nix/fetcher-cache-v*.sqlite*
rm -rf ~/.cache/nix/eval-cache-v5
```

Do not delete `~/.cache/nix/gitv3`. It holds about 694 MB of fetched
repositories. Removal forces a slow re-fetch.

## How to diagnose a problem

```bash
nix flake check          # does the configuration evaluate?
nixos-rebuild dry-build --flake .#volundr
nix eval .#nixosConfigurations.volundr.config.warnings --json   # warning list
nix build .#nixosConfigurations.volundr.config.system.build.toplevel --dry-run
```

The last command prints the full build plan. It shows how many
derivations the build produces and how many it fetches. Use it to
confirm the effect of a change before a commit.

## Rollback

```bash
sudo nixos-rebuild switch --rollback
```

The command reverts system and home configuration together. Both
live in the same generation.
