# Apps and shells wiring

## Zed (`modules/zed.nix`)

NixOS module that also feeds Home Manager via
`home-manager.users.maikel`. `repository = /home/maikel/.config/system`
is absolute on purpose (module is read from a store copy — a relative
path would resolve inside `/nix/store`; update on repo move).
`linkOutOfStore` inlines `config.lib.file.mkOutOfStoreSymlink` (only
reachable from Home Manager modules): a store path whose content is a
symlink outside the store, linked into place on activation.

- `users.users.maikel.packages`: `github-copilot-cli` (Zed edit-prediction
  provider — see `docs/zed/settings.md`), `nixd`, `nil`, `nixfmt`,
  `python315FreeThreading`, `lua-language-server`, `clang`, `clang-tools`
  (`clangd`, `clang-format`), `gcc`, `gdb`, `cmake`, `ninja`. Per-user:
  no system process calls them (see `docs/packages.md` development
  tools).
- `xdg.configFile."zed/settings.json"`: live link — Zed can write it, so
  the theme toggle/settings editor work and land as repo edits (`git diff`
  + commit). The file is intentionally comment-free: Zed's settings editor
  rewrites it from its in-memory model and would discard any comment.
  Rationale lives here and in `docs/zed/settings.md`.
- `xdg.configFile."zed/keymap.json"`: live link, no activation needed.
  Zed never rewrites it; it is comment-free like the rest of the config
  (see `docs/zed/keymap.md`).

## Zen Browser (`modules/zen-browser.nix`)

Via the zen-browser flake's Home Manager module (installed to the user
profile with Sine — the `pkgs.nix` exception, see `docs/packages.md`).
Adopts `profiles."Default Profile"` (`path "63fjfzf6.Default Profile"`,
`isDefault`) so settings land in the daily profile; `sine.enable`.
Mod IDs: https://github.com/sineorg/store/tree/main/mods.

Sine's bootloader is left enabled on purpose: commit `d86993c` proved
it opens a window with an empty mod list. Zen once hung here with no
window mapped, and the trigger was a mod, not the loader. The mod
list (`BetterZenGradientPicker`, `new-icons`) is therefore added one
entry at a time, with a commit after each, so a bad mod can be
identified and removed. The earlier approach — `unwrappedPackage`
supplying `beta-unwrapped` to drop that bootloader from the package —
is gone.

## Nushell (`home.nix`, `config/nushell/`)

`xdg.configFile` maps `config.nu` + `env.nu` (store copies — edit the
repo source, see `docs/shell.md`). `config.nu`: no banner, `buffer_editor
zed`, sqlite history (`max_size 1_000_000`, `sync_on_enter`, `isolation`),
`alias ai = atuin ai inline`; it prepends `~/.cargo/bin` so the
cargo-installed starship wins (the prompt timeout fix is not in
nixpkgs — see `docs/shell.md`) and sources the vendor
autoload entries for starship and atuin. `env.nu`: `std/util path
add` for `~/.local/bin`, `/run/current-system/sw/bin`, and
`~/.cargo/bin`, then boots up x-cmd.

## Bash (`home.nix`, `config/global/bashrc`)

Manages `~/.bashrc` from `bashrc`: the opencode and mimocode bins on
`PATH`, `~/.cargo/bin` (cargo-installed starship, same rationale as in
`config.nu` above), `zoxide init --cmd cd`, atuin init
(`--disable-up-arrow` + completions), `rex completion`, vite-plus env,
aliases (`ls=eza`, `oc=opencode2`, `ai`, `config`, `reload`, `gc`, `y`,
and `chad` = NvChad via `NVIM_APPNAME`), `.env` secret exports, and
`SSH_AUTH_SOCK` pointing at the systemd user ssh-agent socket (see
`docs/shell.md`). The
file sources `/etc/bashrc` for NixOS aliases and
`programs.bash.interactiveShellInit` hooks in terminals — see
`docs/shell.md`.
First activation replaces the unmanaged file (the `backupCommand` no-op,
see `docs/system/flake.md` + troubleshooting).
