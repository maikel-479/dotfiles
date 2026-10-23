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

`systemd.user.targets.graphical-session.unitConfig.Wants` adds the
`xdg-desktop-portal.service` request. Hyprland launched from a TTY never
reaches `graphical-session.target`, and the portal unit declares
`Requisite=` on it, so without this Zed cannot open files.
`config/hypr/config/auto.lua` starts
`nixos-fake-graphical-session.target` to activate the real one. See
`docs/troubleshooting.md`.

## Plasma (`modules/desktop/plasma.nix`) — active

SDDM + Plasma 6. X11 enabled; XKB `us` (also used by SDDM — Plasma on
Wayland uses System Settings → Keyboard → Layouts; `lv3:ralt_switch`).

Darkly Qt style (upstream `github:Bali10050/Darkly` flake input): only
`darkly-qt6` is installed. nixpkgs dropped `darkly-qt5` (outdated KF5
deps), and the upstream Qt5 build targets Qt 5.15.16 while this system
runs 5.15.19, so Qt5 apps could never load it. `qt.enable` +
`qt.platformTheme = "kde"` (not the upstream README's `qt5ct`) so Qt apps
follow Plasma's System Settings, where Darkly is selected under Colors /
Application Style / Window Decorations.

## GNOME (`modules/desktop/gnome.nix`) — inactive

GDM (Wayland) + GNOME. Present but not imported; see `docs/overview.md`
for activation.

## Theming and fonts (`modules/stylix.nix`)

Stylix owns theming and fonts. Base16 `catppuccin-mocha`, dark polarity,
Bibata cursor, and the font set (`lilex`, `geist-font`, `source-serif`,
Noto emoji) system-wide so terminals and editors outside the Home profile
resolve them (see `docs/packages.md`).

Nerd Font builds are required, not cosmetic:

- `fonts.monospace` is `pkgs.nerd-fonts.geist-mono`
  (`GeistMono Nerd Font Mono`) — kitty's `font_family` asks for exactly
  that name, and starship's `nf-cod-terminal_bash` / `nf-linux-nixos`
  symbols only exist in a Nerd Font. The plain `geist-font` has no such
  codepoints, so the shell indicator renders as a tofu box.
- `fonts.packages = [ nerd-fonts.lilex ]` adds `Lilex Nerd Font Mono`, which
  Zed requests as `buffer_font_family`. (`stylix.fonts.packages` is
  read-only — stylix derives it from the four font slots.)

After a font change, restart kitty (or `pkill -USR1 kitty`) — it caches
the resolved font at startup.

**Do not set `targets.qt.enable = false`.** Stylix gates its desktop
auto-detection behind that option, so disabling it leaves
`targets.qt.platform` at its `qtct` default, which resolves to the
Kvantum style. Kvantum ships only a Qt *widget* style plugin, not a QML
module, so every Qt Quick Controls surface in Plasma fails to load and the
screen comes up blank:

```
kwin_wayland: Failed to load overview: .../DesktopBar.qml: module "kvantum" is not installed
plasmashell: Error loading the wallpaper ... ImageStackView.qml: module "kvantum" is not installed
```

Set `targets.qt.platform` instead (`kde`, `gnome`, `lxqt`, `qtct`) to
override the detected value. With Plasma alone, Stylix detects `kde` and
selects the Breeze style. See `docs/troubleshooting.md`.

Kvantum itself is in `pkgs.nix` as
`qt6Packages.qtstyleplugin-kvantum` for the manager and themes. A bare
`kvantum` attribute does not exist in nixpkgs.
