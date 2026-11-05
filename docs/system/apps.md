# Apps and shells wiring

## Zed (`home/modules/zed.nix`)

Home Manager module. `repository` is derived from
`config.home.homeDirectory` (`~/.config/system`), so no username is
hardcoded — but the repo location itself is fixed by design (bashrc
aliases and the Zed agent commands assume it; see README.md). A
relative path would resolve inside `/nix/store`, hence the absolute
path at all.

`linkOutOfStore` builds a store path whose content is a symlink to the
live repo file, linked into place on activation: Zed reads and writes
the real files, and edits land as repo changes (`git diff` + commit).

- `home.packages`: `github-copilot-cli` (Zed edit-prediction provider —
  see `docs/zed/settings.md`), `nixd`, `nil`, `nixfmt`,
  `python315FreeThreading`, `lua-language-server`, `clang`,
  `clang-tools` (`clangd`, `clang-format`), `gdb`, `cmake`,
  `ninja`. Per-user only. `home/home.nix` sets `CC=clang` /
  `CXX=clang++` so builds and LSP defaults agree; `gcc` is absent (see
  `docs/packages.md`).
- `xdg.configFile."zed/settings.json"`: live link — Zed can write it,
  so the theme toggle/settings editor work and land as repo edits.
  Accepted cost: the first save rewrites the file and drops every
  comment; surviving rationale lives here and in `docs/zed/settings.md`.
- `xdg.configFile."zed/keymap.json"`: live link, no activation needed.
  Zed never rewrites it, so its comments are safe (see
  `docs/zed/keymap.md`).

## Zen Browser (`home/modules/zen-browser.nix`)

Via the zen-browser flake's Home Manager module (imported in
`flake.nix`, next to the rex module). Installs to the user profile
with Sine. Adopts `profiles."Default Profile"` (`path
"63fjfzf6.Default Profile"`, `isDefault`) so settings land in the
daily profile; `sine.enable`.
Mod IDs: https://github.com/sineorg/store/tree/main/mods.

Sine's bootloader is left enabled on purpose: commit `d86993c` proved
it opens a window with an empty mod list. Zen once hung here with no
window mapped, and the trigger was a mod, not the loader. The mod list
is therefore added one entry at a time, with a commit after each, so a
bad mod can be identified and removed (see the comment in
`home/modules/zen-browser.nix`). The earlier approach —
`unwrappedPackage` supplying `beta-unwrapped` to drop that bootloader
from the package — is gone.

## Nushell (`home/home.nix`, `config/nushell/`)

`xdg.configFile` maps `config.nu` + `env.nu` (store copies — edit the
repo source, see `docs/shell.md`). `config.nu`: no banner, `buffer_editor
zed`, sqlite history (`max_size 1_000_000`, `sync_on_enter`, `isolation`),
`alias ai = atuin ai inline`. `env.nu`: `std/util path add` for
`~/.local/bin`, the Home Manager profile, and `~/.cargo/bin`, boots up
x-cmd, and loads secrets: eponymous `.env` (gitignored,
bash-style `NAME="value"` lines in the repo root) is `load-env`'d in
every session — interactive included, so `nu -c` scripts see the keys
too. The same file is sourced by `config/bash/bashrc`.

## Bash

Manages `~/.bashrc` from `config/bash/bashrc`: Home Manager profile
on `PATH`, `~/.opencode/bin`, starship init, `zoxide init --cmd cd`,
`alias ls=eza`. NixOS's `/etc/bashrc` is sourced when present (guarded
by a file check, so the same file works on any distro). NixOS-specific
behavior is documented in `docs/shell.md`.
First activation replaces the unmanaged file (use `-b backup` on the
switch — see README.md + troubleshooting).