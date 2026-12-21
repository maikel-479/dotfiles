# Packages

## Package locations

| List | Installation target | Users | Remains after a Home Manager failure |
| --- | --- | --- | --- |
| `environment.systemPackages` (`pkgs.nix`) | `/run/current-system/sw/bin` | you, root, `sudo`, systemd **system** units | yes |
| `users.users.maikel.packages` (`configuration.nix`) | `/etc/profiles/per-user/maikel/bin` | you only, **not** root | yes |
| `home.packages` (`home.nix`) | `~/.local/state/nix/profiles/profile/bin` | you only | **no** |

## All packages live in `pkgs.nix`

This machine has one user. All packages live in
`environment.systemPackages`. `home.nix` contains no `home.packages`.

The reason is failure behavior. If `home.nix` fails to build or fails
to activate, all entries in `home.packages` disappear at the same time.
The shell and the terminal disappear with them. Packages in the system
profile stay available. A defective Home Manager change is then an
inconvenience, not a loss of access.

There is no other difference on a single-user machine. `home.packages`
is the correct tool to share one home configuration across machines,
or to use Home Manager without NixOS.

Desktop modules in `modules/` obey the same rule. `hyprland.nix`
installs its tools through `environment.systemPackages`. Quickshell
comes from the `quickshell` flake input. `home.packages` stays empty
in all files.

Zen Browser is the exception. It comes from its flake's Home Manager
module (see `modules/zen-browser.nix`), which installs it into the
user profile with the Sine engine.

`helium` (the Helium browser) is the other special case: it is not
in nixpkgs. `pkgs.helium` comes from the `helium-flake` overlay,
wired up in `configuration.nix` (`nixpkgs.overlays` +=
`inputs.helium-flake.overlays.default`); without that overlay the
`systemPackages` list fails to evaluate.

`crush` is installed by `modules/crush.nix` through Charm's NixOS
module (`programs.crush`), which adds the `charmbracelet` input's
package to `environment.systemPackages`. Do not add it to `pkgs.nix`
as well. See [system/apps.md](system/apps.md).

`lan-mouse_git` comes from the Chaotic Nyx overlay (`nyx-overlay`),
which is imported in `flake.nix`. If Chaotic is removed, replace it
with a nixpkgs alternative or drop it.

## How to add a package

Add the package to the applicable group in `pkgs.nix`.

Never remove the recovery set from the system profile: `neovim`,
`git`, `wget`, `git-lfs`. These tools restore access after a
defective rebuild.

## `useGlobalPkgs` and `useUserPackages`

These options are set in `flake.nix`. Do not change them:

```nix
useGlobalPkgs = true;   # home.nix's `pkgs` is the system's pkgs
useUserPackages = true;  # Home Manager's profile joins the user profile
```

Without `useGlobalPkgs`, Home Manager uses a separate nixpkgs. The
system can then contain two different builds of one package in two
profiles.

## Development tools

`github-copilot-cli`, `nixd`, `nil`, `nixfmt`,
`python315FreeThreading`, `lua-language-server`, `clang`,
`clang-tools`, `gcc`, `gdb`, `cmake`, and `ninja` live in
`users.users.maikel.packages` (`modules/zed.nix`). Either location
is correct for these tools. They belong to this user only. No
system process calls them.

`clang-tools` provides the language servers and formatters
(`clangd`, `clang-format`); `clang`, `gcc`, `gdb`, `cmake`, and
`ninja` are its compilers and build tools.

`github-copilot-cli` is the exception: it is not a language server,
compiler, or build tool. `config/zed/settings.json` currently sets the
edit-prediction provider to `mercury`, not `copilot`, so Zed does not
call this binary for predictions today; it remains installed for
Copilot CLI workflows.

`kate` is absent from that list and is not installed by any module;
adding it here would be a new installation, not a duplicate.

`devenv` also lives in `users.users.maikel.packages`, from
`modules/dev.nix`. `direnv` is in no list: `programs.direnv`
installs it into the system profile itself. Do not add it to
`pkgs.nix` as well — see [system/dev.md](system/dev.md).

Never add a language runtime (`nodejs`, `python3`, `rustc`) for a
project's benefit. Projects pin their own dependencies in their own
flake, and a system-wide copy shadows that pin. `modules/dev.nix`
deliberately installs none.

If a tool is installed by hand with `nix profile install` and also
belongs in this configuration, remove the profile copy after
activating. `~/.nix-profile` precedes the system profile in `PATH`,
so it silently wins, and it survives a rebuild.

## Build parallelism

```nix
nix.settings.max-jobs = 4;   # simultaneous builds
nix.settings.cores = 4;      # threads per build
```

These values fit 16 cores and 16 GB of RAM. Do not set them to
`"auto"`. `"auto"` selects the core count (16). Sixteen concurrent
builds exhaust the memory of this machine during a large build.
