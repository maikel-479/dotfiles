# Packages

## Package locations

| List | Installation target | Remaining after a failed activation |
| --- | --- | --- |
| `home.packages` (`home/pkgs.nix`, `home/modules/*.nix`) | `~/.local/state/nix/profiles/home-manager/bin` | **no** |
| your hand-installed profile | `~/.nix-profile/bin` | yes |

On a non-NixOS machine there is no system package list to fall back to.
Everything comes from the Home Manager profile. That makes the recovery
set in front of `home/pkgs.nix` (`neovim`, `git`, `wget`, `git-lfs`) the only
safety net if activation breaks: keep it, and keep `home-manager` fast
to re-run rather than avoiding it.

## All packages live in `home/pkgs.nix`

All ordinary tools live in `home.packages` in `home/pkgs.nix`. The other
files add to `home.packages` only what is tied to their purpose:

- `home/modules/zed.nix`: `github-copilot-cli`, `nixd`, `nil`, `nixfmt`,
  `python315FreeThreading`, `lua-language-server`, `clang`,
  `clang-tools` (provides `clangd`, `clang-format`), `gdb`, `cmake`,
  `ninja` (Zed edit-prediction provider + language servers and the
  C/C++ toolchain — see `docs/zed/settings.md`). The compiler env
  (`CC=clang`, `CXX=clang++`) is set in `home/home.nix`. `gcc` is
  deliberately absent everywhere in `home.packages` (it was in the
  recovery set too): compiler wrappers all ship `bin/cc` and `bin/c++`,
  so two wrappers collide in the merged profile env — GNU-specific
  builds pull gcc from their project dev shells.
- `home/modules/stylix.nix`: `nerd-fonts.lilex` and `peano-font`
  (`stylix.fonts.packages` is read-only, so extra fonts go through
  `home.packages`). Peano is Corca's math typeface; the skip is absent
  because Stylix has no "math" slot — it is installed for fontconfig so
  any math consumer can select "Peano" by name.
- `home/modules/dev.nix`: `devenv`.

## Overlay packages (`flake.nix`)

Three custom packages are defined in the `pkgs` overlay of `flake.nix`
and never appear in `home/pkgs.nix`:

- `geist-font`: nixpkgs pins 1.7.0 (Geist + Geist Mono only) — the
  overlay overrides `version`/`srcs` to the current release, which also
  ships Geist Serif and Geist Pixel. The Geist slots in
  `home/modules/stylix.nix` consume it; Pixel has no slot today.
- `breezex-cursor` (2.0.1): ful1e5's extended KDE cursor, not in
  nixpkgs. Builds into Xcursor's layout (`share/icons/BreezeX-*`) for
  `stylix.cursor`; Dark, Light and Black are installed, the cutover
  name is one line in `home/modules/stylix.nix`.
- `peano-font` (1.093): Corca's Peano math typeface. Distributed only
  through corca.app (no GitHub repo, no release file), but the site
  serves the complete font as a static web asset, which `fetchurl`
  pins; the woff2 is decompressed to TTF with fonttools during the
  build because fontconfig cannot use woff2. No upstream license text
  exists, so it is marked unfree.
- `home/modules/dev.nix`: `devenv`.

## Flake-input packages

Like Zed and Toofan, `helium` (the Chrome-based Helium browser) does not
come from nixpkgs: it is consumed straight from the `helium-flake` input
(`packages.<system>.default`) in `home/pkgs.nix`. On NixOS (`main`) the
same browser is exposed system-wide through that flake's overlay.

## Deliberately absent (NixOS-only)

`home/pkgs.nix` ends with the list of what was removed for portability and
why. Two entries deserve their own note:

- **`nix.package` / Lix does not appear at all.** On NixOS the module
  replaced the system's Nix. On a non-NixOS machine the installed Nix
  is the distro's or the installer's; nothing in a user profile may
  shadow it. Restore the Lix pin only if the `main` branch feeds this
  back.
- **GUI applications stay** (`vlc`, `mpv`, `libreoffice`, `appflowy`,
  `kitty`, `ghostty`). They are dangerous on bare Nix only when a full
  system integration is needed; ordinary packaged GUI apps run from the
  profile fine on most distros.

## Deferred GUI packages

`kitty`, `ghostty`, `zed`, `libreoffice`, `appflowy`, `mpv`, `vlc`,
`helium` are installed through `deferToSystem` (`home/pkgs.nix`): the profile
binary is a
small launcher that execs the host's copy when `which` would find one —
that is, when the name exists in `/run/current-system/sw/bin`,
`/usr/local/bin`, `/usr/bin`, or `/bin` — and the Nix copy otherwise.
Whether the host already ships the app is therefore a run-time fact,
not a switch-time fact: the Nix package is still built into the store,
it just never runs while the host's copy exists.

Two consequences: `xterminals` keep working if the distro removes its
ghostty later (the launcher falls back to Nix with no re-evaluation),
and `.desktop` entries in the profile's `share/applications` still
point at Nix copies, so a menu launcher can start the Nix app even when
a system copy exists. Only the command line defers.

CLI tools are deliberately not deferred: when a distro ships them it
usually ships older versions, and the Nix version should win.

## How to add a package

Add the package to `home/pkgs.nix`. Never remove the recovery set.

`direnv` is in no list: `programs.direnv` (home/modules/dev.nix) installs it
itself. Do not add it to `home/pkgs.nix` as well — see
[system/dev.md](system/dev.md).

Never add a language runtime (`nodejs`, `python3`, `rustc`) for a
project's benefit. Projects pin their own dependencies in their own
flake, and a profile-wide copy shadows that pin. `home/modules/dev.nix`
deliberately installs none.

If a tool is installed by hand with `nix profile install` and also
belongs in this configuration, remove the profile copy after
activating. `~/.nix-profile` often precedes the Home Manager profile in
`PATH`, so it silently wins, and it survives a rebuild.
