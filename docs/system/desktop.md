# Desktops and fonts

## Hyprland (`modules/desktop/hyprland.nix`)

Session alongside Plasma and Umbriel; pick one at the SDDM login screen.
`inputs` is declared because NixOS filters module args by signature
(value from `specialArgs` in `flake.nix` — see
`docs/troubleshooting.md` `undefined variable`).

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

## Plasma (`modules/desktop/plasma.nix`)

Plasma 6 (display manager moved to `noctalia.nix`). X11 enabled; XKB
`us` (also the SDDM default — Plasma on Wayland uses System Settings
→ Keyboard → Layouts; `lv3:ralt_switch`).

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

## Noctalia (`modules/desktop/noctalia.nix`)

The Noctalia desktop stack: login screen (SDDM), shell, and the Umbriel
compositor.
Two flake inputs, both pinned to their `cachix` branch (the latest
commit CI has already cached) and deliberately **without**
`inputs.nixpkgs.follows` — overriding either flake's nixpkgs changes its
derivation hashes and every build becomes a local compile. Their caches
are declared in `flake.nix` `nixConfig` (same mechanism as the Zed
cache; see `docs/system/flake.md`).

- **SDDM** (`services.displayManager.sddm`, set in `noctalia.nix`):
  replaced the Noctalia Greeter on greetd, which had earlier replaced
  SDDM itself — exactly one display manager may be enabled. The greeter
  is kept explicitly disabled (`noctalia-greeter.enable = false`) so the
  intent survives refactors; its module gates greetd + polkit +
  AccountsService on `enable`, so this also keeps greetd off. SDDM
  preselects Umbriel via `services.displayManager.defaultSession`
  (`"umbriel"`, the desktop-entry basename). Unlike the greeter, SDDM
  lists sessions from `services.displayManager.sessionPackages`, which
  the Plasma, Hyprland and Umbriel modules populate themselves — no
  `plasma-workspace.sessions` / `xinit` workaround needed.
- **Noctalia shell** (flake NixOS module, `programs.noctalia`):
  installed system-wide so Umbriel's autostart and its
  `spawn noctalia ...` keybinds find it. `recommendedServices.enable`
  adds UPower and power-profiles-daemon (NetworkManager and Bluetooth
  already come from `configuration.nix`). The systemd user service is
  off — Umbriel starts the shell itself. Shell settings live in
  `~/.config/noctalia`, managed by the shell UI, not by Nix.
- **Umbriel** (flake NixOS module, `programs.umbriel`): installs the
  compositor, registers the display-manager session, and configures
  `xdg-desktop-portal-umbriel` for screen sharing. `programs.xwayland`
  is enabled here (Xwayland starts lazily from PATH; do not rely on
  Hyprland's own setting for this).

Umbriel's user configuration is written by the Home Manager module
(`flake.nix` `sharedModules` → `inputs.umbriel.homeModules.default`),
configured in `home.nix`: `general.autostart = [ "noctalia" ]`. Keys not
set fall back to Umbriel's built-in defaults, and only a `[keybinds]`
table replaces the built-in bind set — add one only as a full
replacement. To hand-edit the config live, switch it to an
out-of-store symlink like `config/hypr` instead of `settings`.

## Secrets / keyring (`modules/desktop/secrets.nix`)

Desktop secret storage uses **OO7** (`services.oo7.enable = true`), a modern
Rust Secret Service provider (`org.freedesktop.secrets`). It is
desktop-agnostic, so it works on Hyprland, Plasma, Sway, and other DEs/WMs.

This module also disables other Secret Service providers/PAM hooks
(GNOME Keyring, KWallet PAM unlock, `pass-secret-service`) so OO7 owns
`org.freedesktop.secrets`.

Notes:

- Only one provider should own `org.freedesktop.secrets`. Check with
  `busctl --user status org.freedesktop.secrets`.
- OO7 can migrate existing keyring data (KWallet/GNOME Keyring) on first use,
  but back up `~/.local/share/kwalletd/` before switching.
- For KDE Plasma, prefer a recent Plasma (6.6+) when using OO7 as the backend
  through `ksecretd`/SecretService integration.
- The `oo7` CLI is installed for inspecting Secret Service items.

## Theming and fonts (`modules/stylix.nix`)

Stylix owns theming and fonts: a custom monochrome Base16 scheme sampled
from `assets/wallpapers/midway.jpg` (near-black backdrop, silver
highlights; accents separated by lightness, since the image has no
chroma), dark polarity, Bibata cursor, and the font set (`paper-mono`,
`geist-font`, `source-serif`, Noto emoji) system-wide so terminals and
editors outside the Home profile resolve them (see `docs/packages.md`).
The wallpaper must stay inside the flake and be git-tracked: Stylix
consumes it as a derivation input and pure eval forbids absolute paths
outside the tree.

Nerd Font builds are required, not cosmetic:

- `fonts.monospace` is `pkgs.paper-mono` (`Paper Mono`), the system default.
  `fonts.packages` adds the Nerd Font builds Zed needs: `nerd-fonts.lilex`
  (`Lilex Nerd Font Mono`, Zed's `buffer_font_family`) and
  `nerd-fonts.geist-mono` (`GeistMono Nerd Font Mono`, requested by Zed's
  terminal panel). (`stylix.fonts.packages` is read-only — stylix derives
  it from the four font slots, so extra builds go through the NixOS
  option instead.)
- Starship's `nf-cod-terminal_bash` / `nf-linux-nixos` symbols also need a
  Nerd Font; a plain font renders them as tofu boxes. See `docs/shell.md`.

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
