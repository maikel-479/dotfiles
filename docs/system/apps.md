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
  `python315FreeThreading`. Per-user: no system process calls them (see
  `docs/packages.md` development tools).
- `xdg.configFile."zed/settings.json"`: live link — Zed can write it, so
  the theme toggle/settings editor work and land as repo edits (`git diff`
  + commit). Accepted cost: the first save rewrites the file and drops
  every comment; surviving rationale lives here and in
  `docs/zed/settings.md`.
- `xdg.configFile."zed/keymap.json"`: live link, no activation needed.
  Zed never rewrites it, so its comments are safe (see
  `docs/zed/keymap.md`).

## Zen Browser (`modules/zen-browser.nix`)

Via the zen-browser flake's Home Manager module (installed to the user
profile with Sine — the `pkgs.nix` exception, see `docs/packages.md`).
Adopts `profiles."Default Profile"` (`path "63fjfzf6.Default Profile"`,
`isDefault`) so settings land in the daily profile; `sine.enable`.
Mod IDs: https://github.com/sineorg/store/tree/main/mods.

`unwrappedPackage` supplies the `beta-unwrapped` derivation to drop the
Sine bootloader from the package. That bootloader is `config.js` in
`lib/zen-bin-*`, and it runs at every start, including with
`--safe-mode` and with an empty profile. Symptom of the defect: the
process starts, draws no window, and never exits. The Sine engine and
mod files under `chrome/` remain, so mods still apply. The Sine
section in Settings is gone.

## Nushell (`home.nix`, `config/nushell/`)

`xdg.configFile` maps `config.nu` + `env.nu` (store copies — edit the
repo source, see `docs/shell.md`). `config.nu`: no banner, `buffer_editor
zed`, sqlite history (`max_size 1_000_000`, `sync_on_enter`, `isolation`),
`alias ai = atuin ai inline`. `env.nu`: `std/util path add` for
`~/.local/bin` and `~/.cargo/bin`.

## Bash (`home.nix`, `config/global/bashrc`)

Manages `~/.bashrc` from `bashrc`: opencode bin on `PATH`, starship
init, `zoxide init --cmd cd`, `alias ls=eza`. The file sources
`/etc/bashrc` for NixOS aliases and `programs.bash.interactiveShellInit`
hooks in terminals — see `docs/shell.md`.
First activation replaces the unmanaged file (the `backupCommand` no-op,
see `docs/system/flake.md` + troubleshooting).
