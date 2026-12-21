# Desktops and fonts

## Hyprland (`modules/desktop/hyprland.nix`)

Session alongside Plasma, COSMIC and Umbriel; pick one at the
cosmic-greeter login screen.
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

## COSMIC (`modules/desktop/cosmic.nix`)

System76's Rust/iced desktop (Wayland) with its own greeter.
`services.desktopManager.cosmic.enable` (the wiki's option name; the
older `services.displayManager.cosmic` path does not exist) and
`services.displayManager.cosmic-greeter.enable`. Exactly one display
manager may run, so SDDM is forced off here (`lib.mkForce false`)
even though `noctalia.nix` still enables it. Also
`services.system76-scheduler.enable` and
`COSMIC_DATA_CONTROL_ENABLED=1` (background clients may own the
clipboard; all windows then share clipboard access). Autologin is
left commented out because it would skip the greeter. COSMIC stores
its config as RON under `~/.config/cosmic/`; NixOS has no declarative
options for it. `defaultSession` is still `"umbriel"` from
`noctalia.nix`, so pick COSMIC in the greeter's session list or change
it.

Home-manager pins a curated subset of COSMIC's RON config
(`config/cosmic/`, wired in `home.nix`): keyboard options, touchpad
click method, wallpaper, and the Dark theme accent (`#89B4FA`,
Catppuccin Mocha blue, written to both the theme Builder and the
generated theme files, since editing the Builder does not regenerate
the theme). The imported appearance is kept at
`config/cosmic/themes/catppuccin-mocha-blue+round.ron` for COSMIC
Settings' theme import. COSMIC Settings writes
these files at runtime, so GUI changes to pinned settings are replaced
on the next home-manager switch; everything unpinned stays imperative.

At every COSMIC login `cosmic-settings-daemon` regenerates
`~/.config/gtk-4.0/cosmic/{dark,light}.css`, points
`~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css` at them, and
moves the previous links to `gtk.css.bak`. Stylix's GTK target also owns
those two paths, so Home Manager's next activation refuses to clobber the
foreign symlinks (its `backupCommand` only applies to regular files).
`home.nix` sets `force = true` on both `gtk.css` entries so Home Manager
reclaims them on switch; see `docs/troubleshooting.md`.
Wallpaper must be raster: `cosmic-bg` cannot render SVG, so the
Catppuccin SVG is pre-rendered to `assets/wallpapers/catppuccin-mocha.png`.

## GNOME (`modules/desktop/gnome.nix`) — inactive

GDM (Wayland) + GNOME. Present but not imported; see `docs/overview.md`
for activation.

## Noctalia (`modules/desktop/noctalia.nix`)

The Noctalia desktop stack: login screen (SDDM, superseded by
`cosmic-greeter` while `cosmic.nix` is imported), shell, and the Umbriel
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
- The `oo7` CLI is installed for inspecting Secret Service items. The
  binary is `oo7-cli`, not `oo7`.

### Multiple secrets for one service (multiple accounts)

A secret's identity is `(service, account)`, never just the service:
two OpenRouter keys from two accounts are two entries, not one entry
and a commented-out spare. Environment variables complicate this — a
process env holds one value per name — so keep two layers apart:

- **Vault layer (oo7):** one entry per account. Attributes:
  `service=<service>`, `account=<stable nickname>` (e.g. `main`,
  `afolabi`, `work` — pick names you recognise, not emails),
  `status=active|inactive`, and `var=<ENV_NAME>` for env-backed
  secrets so they can be looked up by the name shells/tools expect.
  Labels should read well in a keyring UI, e.g.
  `env OPENROUTER_AFOLABI_API_KEY (inactive account)`.
- **Env layer (the canonical variable):** the plain name
  (`OPENROUTER_API_KEY`) mirrors whichever account is active. Only
  the active account is loaded into shell environments (see below);
  inactive accounts stay in oo7 only. Env is inherited by every
  child process, so inactive secrets should not be loaded routinely
  "just in case".

Do not keep spare keys as commented lines in `.env`: a comment is
still plaintext — readable by editors, backups, and anything else
that touches the file — and uncommenting by accident silently
switches accounts. Store the spare in oo7 instead.

Adding an account (prompted, value never echoed):

```sh
oo7-cli store 'env OPENROUTER_AFOLABI_API_KEY (inactive account)' \
  var=OPENROUTER_AFOLABI_API_KEY service=openrouter \
  account=afolabi status=inactive
```

Switching the active account updates the canonical entry (storing
with matching attributes replaces the secret):

```sh
oo7-cli lookup --secret-only var=OPENROUTER_AFOLABI_API_KEY \
  | oo7-cli store 'env OPENROUTER_API_KEY' var=OPENROUTER_API_KEY
```

Then restart the shell/app: already-running processes keep the
value they inherited. Rotating a key updates its account entry,
plus the canonical mirror if that account is active. Deleting the
oo7 entry does not revoke the key at the provider — do that there.

Prefer an app's native account switching where it has one (`gh auth
switch`, Zed's per-URL keyring entries, pi/opencode providers):
each account entry is then fetched directly and no env mirror is
needed. The mirror is the fallback for env-only tools. Beware
duplicated copies drifting: pi's `auth.json` google/MiMo keys happen
to equal `GOOGLE_API_KEY`/`MIMO_API_KEY` here, while its OpenRouter
key is a third, different key. When the same provider exists in
several tools, decide which copy is authoritative instead of
assuming they stay in sync.

### Env vars from oo7 (`config/nushell/env.nu`)

`env.nu` is the allowlist bridge from oo7 to shells: every name in
its `secret_vars` list is fetched with
`oo7-cli lookup --secret-only var=<NAME>` at shell startup and
`load-env`ed. Inactive account variables are deliberately excluded
from that list. (Transitional state: a legacy `.env` fallback block
runs first and the oo7 overlay wins; remove the fallback and delete
`.env` only after a rebuild has activated the overlay and a fresh
shell verified without it.)

Adding a new env-backed secret:

1. Store it: `oo7-cli store 'env <NAME>' var=<NAME>`.
2. Add `<NAME>` to `secret_vars` in `config/nushell/env.nu`.
3. Open a new shell (`env.nu` is live-linked to the repo by `home.nix`,
   so no rebuild is needed; see `docs/system/home.md`).

Verify by length only, never by printing the value:
`$env.<NAME> | str length` in Nushell should match the stored
secret's length. If oo7 is locked or unreachable at shell startup
the lookup yields nothing and the variable is simply absent —
shells must keep starting.

### Secrets that cannot connect to oo7 directly

- **Zen/Firefox logins** live in the profile (`logins.json` +
  `key4.db`), not in Secret Service. Use the browser's Primary
  Password, or a password-manager extension; an oo7 entry will not
  autofill.
- **OAuth refresh-token stores** (pi `openai-codex`/`radius`,
  opencode `openai`, in their own `auth.json` files, mode `0600`)
  have no env equivalent. Leave them in the tool's file, or switch
  that provider to an API key supplied from oo7 if API billing is
  acceptable. Do not copy OAuth tokens into env vars.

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
