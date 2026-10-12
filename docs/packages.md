# Packages

## Where they go

| List | Installs to | Available to | Survives a Home Manager failure |
| --- | --- | --- | --- |
| `environment.systemPackages` (`pkgs.nix`) | `/run/current-system/sw/bin` | you, root, `sudo`, systemd **system** units | yes |
| `users.users.maikel.packages` (`configuration.nix`) | `/etc/profiles/per-user/maikel/bin` | you only, **not** root | yes |
| `home.packages` (`home.nix`) | `~/.local/state/nix/profiles/profile/bin` | you only | **no** |

## Why everything is in `pkgs.nix`

On this single-user machine, packages live in `environment.systemPackages` and
`home.nix` has no `home.packages` at all.

The reason is failure behaviour. If `home.nix` fails to build or activate,
everything in `home.packages` disappears at once — including your shell and
terminal. With packages in the system profile, a broken Home Manager change is
an inconvenience instead of a lockout.

There is no other benefit to splitting them on a single-user machine. Home
Manager's `home.packages` is the right tool when you want one home config
portable across several machines, or when you are not on NixOS at all.

Desktop modules under `modules/` follow the same rule: `hyprland.nix`
installs its tools via `environment.systemPackages`, and Quickshell comes
from the `quickshell` flake input. `home.packages` stays empty everywhere.

## Adding a package

Add it to the matching group in `pkgs.nix`.

The recovery set — `neovim`, `git`, `wget`, `git-lfs` — stays in the system
profile permanently. That is your way back in if a rebuild goes wrong.

## `useGlobalPkgs` and `useUserPackages`

Set in `flake.nix`, leave them alone:

```nix
useGlobalPkgs = true;   # home.nix's `pkgs` is the system's pkgs
useUserPackages = true;  # Home Manager's profile joins the user profile
```

Without `useGlobalPkgs`, Home Manager resolves its own nixpkgs and you can end
up with two different builds of the same package in two profiles.

## Development tools

`nixd`, `nil`, `nixfmt` and `python315FreeThreading` are in
`users.users.maikel.packages`. Either location works for these — they are
yours alone and nothing system-wide calls them.

Note that `kate` is deliberately **not** listed there. The Plasma module
already installs it system-wide, and listing it twice was a duplication.

## Build parallelism

```nix
nix.settings.max-jobs = 4;   # simultaneous builds
nix.settings.cores = 4;      # threads per build
```

Sized for 16 cores / 16 GB RAM. Do not set these to `"auto"` — that equals the
core count (16), meaning 16 concurrent builds, which will OOM this machine on a
heavy build.