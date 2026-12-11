# Home Manager

Source: `home.nix`, imported as `home-manager.users.maikel` in
`flake.nix`. Scope: dotfiles and session state only. `pkgs` here is the
system nixpkgs (`useGlobalPkgs`, see `docs/system/flake.md`), so no
version skew. `config` is Home Manager's out-of-store helper — reachable
here because this is a Home Manager module; NixOS modules (e.g.
`modules/zed.nix`) inline the equivalent instead.

## No packages here

Deliberately no `home.packages`: if this file fails to build/activate,
everything in it disappears including the shell. `environment.systemPackages`
in `pkgs.nix` survives (see `docs/packages.md`). Fonts are system-wide
for the same reason (editors/terminals run outside the Home profile).

`home.stateVersion = "26.05"` records the release this config was written
against so upstream keeps option semantics stable — don't change without
reading the release notes.

## Files

- `home.file`: dotfile map (store copy symlinked into place — never edit
  in place; edit the source and rebuild). Only `.bashrc` is managed today;
  the commented `nvim` template was removed.
- `xdg.configFile."hypr"`: live link into the repo
  (`mkOutOfStoreSymlink /home/maikel/.config/system/config/hypr`) —
  Hyprland reloads on save, no rebuild. Absolute path on purpose: Nix
  reads this module from a store copy, so a relative path would resolve
  inside `/nix/store`. Update on repo move. Seed: default config Hyprland
  generated on first run. No Home Manager Hyprland module on purpose —
  its systemd integration conflicts with the UWSM launch in
  `modules/desktop/hyprland.nix`. See `docs/hypr/overview.md`.
- Shell and tool dotfiles wired directly here from `config/` sources:
  nushell `config.nu`/`env.nu`, bash `bashrc`, `starship.toml`, git
  `config` + `commit-template.txt`.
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
