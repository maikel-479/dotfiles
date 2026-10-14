# Desktops and fonts

## Hyprland (`modules/desktop/hyprland.nix`)

Session alongside Plasma; pick one in SDDM. `inputs` is declared because
NixOS filters module args by signature (value from `specialArgs` in
`flake.nix` — see `docs/troubleshooting.md` `undefined variable`).

`programs.hyprland.enable`, `withUWSM = true` (recommended systemd/UWSM
launch per wiki Hyprland install), `xwayland.enable`. Packages
(`environment.systemPackages` per `docs/packages.md`): `grim`,
`hyprcursor`, `hypridle`, `hyprlock`, `hyprsunset`, `qt6.qtdeclarative`,
`slurp`, `matugen`, `hyprlauncher`, `gamescope` (per
wiki extra/performance — fixes most Wayland/Hyprland game issues,
esp. Proton), `playerctl` + `brightnessctl` (media/brightness keybinds in
`docs/hypr/bindings.md`), Quickshell from flake inputs (upstream HEAD;
nixpkgs lags).

## Plasma (`modules/desktop/plasma.nix`) — active

SDDM + Plasma 6. X11 enabled; XKB `us` (also used by SDDM — Plasma on
Wayland uses System Settings → Keyboard → Layouts; `lv3:ralt_switch`).

## GNOME (`modules/desktop/gnome.nix`) — inactive

GDM (Wayland) + GNOME. Present but not imported; see `docs/overview.md`
for activation.

## Fonts (`modules/fonts.nix`)

`lilex`, `nerd-fonts.lilex` (Zed UI + buffer faces — see
`docs/zed/settings.md`), `geist-font`, `nerd-fonts.geist-mono`.
System-wide so terminals/editors outside the Home profile resolve them
(see `docs/packages.md`).
