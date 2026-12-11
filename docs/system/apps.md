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
  The file is intentionally comment-free: Zed's settings editor rewrites
  it from its in-memory model and would discard any comment. Rationale
  lives here and in `docs/zed/settings.md`.
- `xdg.configFile."zed/keymap.json"`: live link, no activation needed.
  Zed never rewrites it; it is comment-free like the rest of the config
  (see `docs/zed/keymap.md`).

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
(`BetterZenGradientPicker`, `new-icons`) is therefore added one entry at
a time, with a commit after each, so a bad mod can be identified and
removed (see the comment in `home/modules/zen-browser.nix`). The earlier approach —
`unwrappedPackage` supplying `beta-unwrapped` to drop that bootloader
from the package — is gone.

## Nushell (`home/home.nix`, `config/nushell/`)

`xdg.configFile` maps `config.nu` + `env.nu` (store copies — edit the
repo source, see `docs/shell.md`). `config.nu`: vi edit mode, no banner,
`buffer_editor zed`, the kitty keyboard protocol, OSC 7 shell
integration, a blinking-line/block cursor per mode, sqlite history
(`max_size 1_000_000`, `sync_on_enter`, `isolation`), `alias ai = atuin
ai inline`, `alias oc = opencode2`. It prepends `~/.cargo/bin` and
`~/.opencode/bin` to `PATH`, sources the vendor autoload entries for
atuin completions, starship, and zoxide, and installs a `pre_prompt`
hook that loads a directory's `direnv` environment.
`env.nu`: `std/util path add` for `~/.local/bin`, `~/.opencode/bin`, the
Home Manager profile, and `~/.cargo/bin`, boots up x-cmd, and loads
secrets: eponymous `.env` (gitignored, bash-style `NAME="value"` lines in
the repo root) is `load-env`'d in every session — interactive included,
so `nu -c` scripts see the keys too. It then overlays Secret Service
values from `oo7-cli` for the API keys it knows, each lookup guarded so
systems without oo7 keep working. The same `.env` file is sourced by
`config/bash/bashrc`.

## Bash

Manages `~/.bashrc` from `config/bash/bashrc`: the Home Manager profile
and `~/.local/bin` on `PATH`, plus `~/.opencode/bin`, `~/.mimocode/bin`,
and `~/.cargo/bin`; guarded starship init, `zoxide init --cmd cd`, atuin
init (`--disable-up-arrow`) with completions, `rex completion`,
vite-plus env when present, and a guarded direnv hook. Aliases include
`ls=eza`, `oc=opencode2`, `ai`, `config`, `reload`, `gc`, `y`, and
`chad` = NvChad via `NVIM_APPNAME`; `devsh` enters a devenv shell. It
exports the `.env` secrets with `set -a`, silences direnv's status log,
and sources `/etc/bashrc` when present (guarded by a file check, so the
same file works on any distro). NixOS-specific behavior is documented in
`docs/shell.md`.
First activation replaces the unmanaged file (use `-b backup` on the
switch — see README.md + troubleshooting).