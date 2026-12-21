# Home Manager

Source: `home.nix`, imported as `home-manager.users.maikel` in
`flake.nix`. Scope: dotfiles and session state only. `pkgs` here is the
system nixpkgs (`useGlobalPkgs`, see `docs/system/flake.md`), so no
version skew. Every repo-backed file uses
`config.lib.file.mkOutOfStoreSymlink`: the Home Manager store path is a
symlink to the absolute path under `/home/maikel/.config/system/`, so
repo edits apply without a rebuild. NixOS modules (e.g. `modules/zed.nix`)
reach the same helper through
`config.home-manager.users.maikel.lib.file.mkOutOfStoreSymlink`.

## No packages here

Deliberately no `home.packages`: if this file fails to build/activate,
everything in it disappears including the shell. `environment.systemPackages`
in `pkgs.nix` survives (see `docs/packages.md`). Fonts are system-wide
for the same reason (editors/terminals run outside the Home profile).

`home.stateVersion = "26.05"` records the release this config was written
against so upstream keeps option semantics stable — don't change without
reading the release notes.

## Files

- All repo-backed files are live links through the `live` helper, which
  calls `mkOutOfStoreSymlink` with the absolute
  `/home/maikel/.config/system` path (Nix reads modules from a store copy,
  so a relative path would resolve inside `/nix/store`; update on repo
  move). Editing a linked file in the repo applies immediately; adding or
  removing a managed path still needs a rebuild.
- `home.file`: only `.bashrc` (`config/global/bashrc`); the commented
  `nvim` template was removed.
- `xdg.configFile`: nushell `config.nu`/`env.nu`, `starship.toml`, git
  `config` + `github` + `tangled` + `gitmessage.txt`, the pinned COSMIC
  subset, and `hypr` (`config/hypr`).
  `systemd/user/plasma-kwallet-pam.service` is masked to `/dev/null`.
  Zed's `settings.json`/`keymap.json` are live-linked from
  `modules/zed.nix`.
- `xdg.configFile."hypr"`: Hyprland reloads on save, no rebuild. Seed:
  default config Hyprland generated on first run. No Home Manager Hyprland
  module on purpose — its systemd integration conflicts with the UWSM
  launch in `modules/desktop/hyprland.nix`. See `docs/hypr/overview.md`.
- COSMIC: pinned subset. COSMIC Settings writes these files at runtime;
  because they are live links, GUI changes land in the repo files instead
  of being reverted on the next switch.
- `stylix.targets.zen-browser.enable = false`. Stylix wrote
  `chrome/userChrome.css`/`userContent.css` into the profile, overriding
  Zen's own chrome; Zen ships its own mods, and its Sine engine handles
  userChrome under `chrome/sine-mods/`.
- `home.sessionVariables`: `EDITOR = zed`, `CC = clang`,
  `CXX = clang++`, `OLLAMA_MODELS = /data/models/ollama`,
  `HF_HOME = /data/models/huggingface`. Reaches login-session processes
  only; for `sudo`/services use `environment.variables` in
  `configuration.nix`. See `docs/system/configuration.md` for `/data`.
- `programs.rex` + `services.rex`: Rex's personal server runs as a
  systemd user service ("systemctl --user start rex" to restart after
  "rex server stop"). The service stops at logout, ending its sessions;
  run "loginctl enable-linger" once to keep it alive while logged out.
- `programs.ssh.enable = true`.
- `programs.home-manager.enable = true` (self-management).

## Git identities

`config/git/config` is live-linked to `~/.config/git/config`. The default
`user.email` is the Tangled DID (`did:plc:ioelmsqpxddh4s5d3w25w7me`);
`includeIf` rules switch it by remote URL by including
`~/.config/git/github`
(`177664873+maikel-479@users.noreply.github.com`) or
`~/.config/git/tangled` (the DID). Both include files are live links to
`config/git/github` and `config/git/tangled`.

- GitHub remotes: `git@github.com:*/*`,
  `ssh://git@github.com/*/*`, `https://github.com/**`, and the `gh:` and
  `4i:` insteadOf aliases.
- Tangled remotes: `*@tangled.org:*`, `*@tangled.org:*/*`,
  `ssh://*@tangled.org/**`, and `https://tangled.org/**`.
- A repo with both remotes (this dotfiles repo) matches both groups; the
  GitHub rules appear later and win, except on the
  `maikel/nix-substituters-tangled` branch, where an `onbranch:` rule
  points back at the Tangled identity.
- Git's `hasconfig` glob does not let `*` cross `/`, so remote patterns
  need `*/*` or `**`.
- Check the effective identity with
  `git config --show-origin --get user.email` inside a repo.
