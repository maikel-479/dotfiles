# Apps and shells wiring

## Zed (`modules/zed.nix`)

NixOS module that also feeds Home Manager via
`home-manager.users.maikel`. `repository = /home/maikel/.config/system`
is absolute on purpose (module is read from a store copy — a relative
path would resolve inside `/nix/store`; update on repo move).
`live` calls `config.home-manager.users.maikel.lib.file.mkOutOfStoreSymlink`:
a store path whose content is a symlink outside the store, linked into
place on activation.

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

`xdg.configFile` maps `config.nu` + `env.nu` as live links
(`mkOutOfStoreSymlink`, see `docs/system/home.md`). `config.nu`: no
banner, `buffer_editor zed`, sqlite history (`max_size 1_000_000`,
`sync_on_enter`, `isolation`),
`alias ai = atuin ai inline`; it prepends `~/.cargo/bin` so the
cargo-installed starship wins (the prompt timeout fix is not in
nixpkgs — see `docs/shell.md`) and sources the vendor
autoload entries for starship and atuin. `env.nu`: `std/util path
add` for `~/.local/bin`, `/run/current-system/sw/bin`, and
`~/.cargo/bin`, then boots up x-cmd.

## Bash (`home.nix`, `config/global/bashrc`)

Manages `~/.bashrc` as a live link to `bashrc`: the opencode and
mimocode bins on `PATH`, `~/.cargo/bin` (cargo-installed starship, same rationale as in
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

## Crush (`modules/crush.nix`)

Enables Crush through `inputs.charmbracelet.nixosModules.crush`, the
NixOS module from [Charm's NUR repository](https://github.com/charmbracelet/nur).
The Home Manager module is deliberately not used. The NixOS module
installs the package into `environment.systemPackages` and serializes
`programs.crush.settings` into `/etc/crush/crush.json`, the system-wide
config Crush reads below every user and project config.

The `charmbracelet` flake input is the Crush CLI source because nixpkgs
receives Crush releases late: the pinned nixpkgs had 0.105.0 while
Charm's NUR repository already shipped 1.1.0. The input follows
`nixpkgs`, so the system keeps one nixpkgs and only the package
expression comes from the Charm repository.

`providers.subq` points at SubQ's OpenAI-compatible endpoint. The API
key is the literal `$SUBQ_API_KEY` reference, expanded by Crush at load
time from the environment (see `config/global/bashrc`), so no secret is
written into the world-readable `/etc/crush/crush.json`.

The Charm NUR module fills every provider field with the Crush JSON
schema defaults, and two of those defaults break a plain API-key
provider: `auth.kind` defaults to `oauth` with no authorization server,
which makes Crush skip the provider, and `catalog` defaults to
`{ method = "GET" }`, which Crush rejects with `a catalog needs both a
url and a program`. The module therefore pins `auth.kind = "api_key"`
and declares the catalog explicitly. `catalog.url` is SubQ's Models API
(`GET https://api.subq.ai/v1/models`); the jq program keeps only the
`subq-savant-*` family (the `subq-snap-*` models are Decisions-only, not
Chat Completions) and supplies the 4M context window, 32k default
output, and the `low`/`high`/`max` reasoning effort levels SubQ
documents, defaulting to `high`. `discover_models = false` stops the
generic `/v1/models` probe from running alongside the catalog; the
declared `subq-savant-latest` model stays as the fallback when the
catalog cannot be fetched.

The former `~/.config/crush/crush.json` is kept as `crush.json.bak`: a
user config outranks the system-wide file and would silently shadow
every setting made here.
