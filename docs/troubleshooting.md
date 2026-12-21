# Troubleshooting

## Home Manager refuses files: `would be clobbered`

Home Manager never overwrites a file that it did not create. The
activation fails and names each file:

```
Existing file '/home/maikel/.bashrc' would be clobbered
```

This occurs on the first switch after a file enters management. The
system generation still activates. Only the Home Manager files stay
unchanged.

`flake.nix` sets `home-manager.backupCommand = "true"`. The move to
`*.backup` is then a no-op, and the activation links the managed copy
in place.

This only applies to regular files. Home Manager's collision check never
honors the backup command for a symlink that points outside a Home Manager
generation. COSMIC's `cosmic-settings-daemon` does exactly that on every
COSMIC login: it writes `~/.config/gtk-4.0/cosmic/{dark,light}.css`,
replaces `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css` with
symlinks to them, and saves the old links as `gtk.css.bak`. Since Stylix's
GTK target also manages those two paths, the next switch fails with:

```
Existing file '/home/maikel/.config/gtk-3.0/gtk.css' would be clobbered
Existing file '/home/maikel/.config/gtk-4.0/gtk.css' would be clobbered
```

`home.nix` sets `force = true` on both `xdg.configFile."gtk-3.0/gtk.css"`
and `xdg.configFile."gtk-4.0/gtk.css"`, so Home Manager reclaims them
instead of aborting. See `docs/system/desktop.md` (COSMIC).

Do not set `backupFileExtension` for this. Zen writes `~/.gtkrc-2.0` on
every run. The first activation moves that file to `*.backup`, and the
next activation fails again because the backup exists. A file that the
browser rewrites always returns to this error.

## `undefined variable 'inputs'`

A module uses `inputs` but does not declare it in its argument list:

```
{ pkgs, ... }:            # error
{ pkgs, inputs, ... }:    # correct
```

NixOS filters module arguments through each module's own signature.
`specialArgs` in `flake.nix` provides `inputs`, but only modules that
request it receive it. This defect once affected `pkgs.nix` when it
used `inputs.zed`.

The same rule applies to `config`, `pkgs`, `lib`, and other arguments.

## `file 'nixos-config' was not found in the Nix search path`

The command ran without `--flake`. See
[rebuilding.md](rebuilding.md#--flake-volundr-is-mandatory).

## `getting status of '.../somefile.nix': No such file or directory`

Two different causes produce this error.

**The file has no git tracking.** Flakes copy tracked files only. Run
`git add` on each new file that a module imports.

**The file is imported but absent.** This follows deletion of a file
without removal of its entry from `imports` in `configuration.nix`.
Nix reports the missing file, not the defective import.

## `git-lfs` errors

```
Downloading examples/play_from_disk/change-sophie.wav (570 KB)
Error downloading object: ... Smudge error ...
error: external filter 'git-lfs filter-process' failed
fatal: examples/play_from_disk/change-sophie.wav: smudge filter lfs failed
```

One of Zed's cargo git dependencies (`livekit-rust-sdks`) stores
`.wav` files through Git LFS. Nix fetches that dependency during
**evaluation**. The fetch makes `git` call the LFS smudge filter.

Two conditions must hold:

1. `git-lfs` must be on `PATH` — it is, through `pkgs.nix`.
2. The LFS smudge must download nothing.

For the second condition, `configuration.nix` sets:

```nix
environment.variables.GIT_LFS_SKIP_SMUDGE = "1";
```

The `.wav` files are example assets in `examples/play_from_disk/`.
Zed does not need them for compilation. It is safe to skip the
download.

**Use an environment variable, not `~/.gitconfig`.** The git fetcher
of Nix runs in a restricted environment. It does not read the global
git configuration. A global smudge setting has no effect here. It
seems to work only because the fetch is already cached. The failure
returns after the cache is cleared.

If this error occurs, the environment variable is not active yet. It
reaches `/etc/set-environment` only after a successful switch. For
the first rebuild, run:

```bash
GIT_LFS_SKIP_SMUDGE=1 sudo nixos-rebuild switch --flake .#volundr
```

## Builds stall, or Zed compiles from source

**Check the trust status.** Nix ignores restricted settings
(`substituters`, `trusted-public-keys`) for users without trust. If
`maikel` is absent from `nix.settings.trusted-users`, the Zed cache
from `flake.nix` has no effect for each non-`sudo` `nix build`:

```
warning: ignoring untrusted substituter 'https://zed.cachix.org',
you are not a trusted user
```

Check the active file with `grep trusted-users /etc/nix/nix.conf`.
It must list `root` and `maikel`. This file changes only after a
successful `switch`.

**The binary cache block.** Nix reads `nixConfig` from the invoked
flake only, never from its inputs. The flake of Zed declares its own
cache, and Nix ignores that declaration. `flake.nix` repeats it for
this reason. If you remove that block, Nix compiles Zed from source:
hundreds of Rust crates, many hours.

## Prompts about substituters

```
The following settings require your decision:
- extra-substituters = https://zed.cachix.org
Do you want to allow configuration settings to be applied?
(yes for now/Allow always/no/No to all)
```

The accepted answers are the **full words** or their numbers —
`1`–`4`. The input `y` selects nothing. That is why the prompt
returns at the next command.

Select **`Allow always`** (option `2`). The answer "yes for now"
lasts for one command only. The prompt then returns each time.

Two more settings stop the prompt completely:

```nix
nix.settings.accept-flake-config = true;      # no more prompts
nix.settings.trusted-users = [ "maikel" ];     # permit restricted settings
```

`configuration.nix` sets both. Both are active — verify them with:

```bash
grep -E "accept-flake-config|trusted-users" /etc/nix/nix.conf
```

`trusted-users` joins its `[ "root" ]` default. List the additional
users only. The entry `[ "root" "maikel" ]` produces
`root root maikel`.

Note that `trusted-users` grants the use of restricted settings,
with substitution of store paths. An entry is close to root access.
It is correct for your own account on a single-user machine.
Consider each additional entry with care.

Both settings reach `/etc/nix/nix.conf` only after a successful
`switch`. On a new installation, the prompt stays until then.

## Flake cache after deletion of a file

If `nix flake check` reports a file that is already deleted, clear
the fetcher cache:

```bash
rm -f ~/.cache/nix/fetcher-cache-v*.sqlite*
rm -rf ~/.cache/nix/eval-cache-v5
```

Do not delete `~/.cache/nix/gitv3`. It holds about 694 MB of fetched
repositories. Removal forces a slow re-fetch.

## How to diagnose a problem

```bash
nix flake check          # does the configuration evaluate?
nixos-rebuild dry-build --flake .#volundr
nix eval .#nixosConfigurations.volundr.config.warnings --json   # warning list
nix build .#nixosConfigurations.volundr.config.system.build.toplevel --dry-run
```

The last command prints the full build plan. It shows how many
derivations the build produces and how many it fetches. Use it to
confirm the effect of a change before a commit.

## Plasma boots to a blank screen

The session starts, the password works, and the display stays black.

```
kwin_wayland: Failed to load overview: .../DesktopBar.qml: module "kvantum" is not installed
plasmashell: Error loading the wallpaper ... ImageStackView.qml: module "kvantum" is not installed
```

Check the Qt style Stylix selected:

```bash
grep -E "QT_STYLE_OVERRIDE|QT_QPA_PLATFORMTHEME" ~/.config/environment.d/10-home-manager.conf
```

`QT_STYLE_OVERRIDE=kvantum` is the cause. Kvantum provides a Qt *widget*
style plugin (`libkvantum.so`) but no QML module, so Qt Quick Controls
cannot resolve it and every Plasma surface fails to load.

**Do not fix this by installing the Kvantum package.** It is already
installed, and installing it again changes nothing — the widget plugin and
the QML module are different things. Confirm with:

```bash
find "$(readlink -f /etc/profiles/per-user/$USER/lib/qt-6/plugins/styles/libkvantum.so | cut -d/ -f1-5)" -name '*.qml'
```

Setting `targets.qt.enable = false` in `modules/stylix.nix` causes this:
Stylix gates its desktop auto-detection behind that option, so disabling it
leaves `targets.qt.platform` at the `qtct` default, which maps to Kvantum.
Home Manager keeps its own `enable` (`autoEnable = nixosConfig != null`), so
it stays on and applies the broken style. The option is no longer set in
`modules/stylix.nix`; config files carry no comments or disabled templates,
so do not reintroduce it as a "safe" toggle. Let Stylix detect Plasma and
override `targets.qt.platform` only when the detected value is wrong.
Verify before rebuilding:

```bash
nix eval --impure --expr '
  let f = builtins.getFlake "git+file:///home/maikel/.config/system";
  in f.nixosConfigurations.volundr.config.home-manager.users.maikel.qt.style.name'
```

`"breeze"` is correct for Plasma. The value only reaches your session after
a successful `switch`, since the environment file is generated then.

## `undefined variable 'kvantum'` in `pkgs.nix`

nixpkgs has no top-level `kvantum` attribute. Use the namespaced one:

```nix
qt6Packages.qtstyleplugin-kvantum
```

## Zed: extension install fails with `libtinfo.so.6`

```
Failed to install dev extension: compiling grammar '<name>'
failed to compile <name> parser with clang:
  ~/.local/share/zed/extensions/build/wasi-sdk/bin/clang:
  error while loading shared libraries: libtinfo.so.6: cannot open shared
  object file: No such file or directory
```

Zed's bundled WASI SDK `clang` is not Nix-patched, so it cannot load
`libstdc++.so.6` or `libtinfo.so.6`. `LD_LIBRARY_PATH` does not help — Zed
clears it before starting the server. See
[zed/extensions.md](zed/extensions.md) for the RPATH fix.

## Zed: `Could not activate remote peer 'org.freedesktop.portal.Desktop'`

```
org.freedesktop.zbus.Error: Could not activate remote peer
'org.freedesktop.portal.Desktop': startup job failed
```

Zed opens files and resolves links through the desktop portal. The portal
is not running, so that name is absent from the session bus.

The package is installed and present in the system closure. That is not
the fault. `xdg-desktop-portal.service` fails on every attempt:

```bash
journalctl --user -u xdg-desktop-portal.service
```

```
xdg-desktop-portal.service: Job xdg-desktop-portal.service/start failed
with result 'dependency'.
```

`Dependency failed` means the job never reached the binary. Two
properties of the unit cause it.

**`Requisite=graphical-session.target`.** `Requisite` fails the start
job outright when the target is not *already* active — unlike `Requires`,
it does not pull the target in and wait. Check it:

```bash
systemctl --user is-active graphical-session.target
```

It reports `inactive`, because Hyprland can run outside a
display-manager session and nothing then ever activates the target. The
target carries `RefuseManualStart=yes`, so it cannot simply be started
by name:

```
Failed to start graphical-session.target: Operation refused, unit
graphical-session.target may be requested by dependency only
```

**No `[Install]` section.** The unit has none, and no symlink exists in
any `.wants/` directory:

```bash
systemctl --user cat xdg-desktop-portal.service | grep -A2 '\[Install\]'
find /etc/systemd/user ~/.config/systemd/user -name '*xdg-desktop-portal*'
```

So nothing requests the service even once the target is active. The
obvious `systemctl --user enable` does not help either — it reports
`The unit files have no installation config`.

### The fix

Start **`nixos-fake-graphical-session.target`**, not
`graphical-session.target`. NixOS defines it in
`nixos/modules/services/x11/display-managers/default.nix` as
`BindsTo=graphical-session.target`, and a `BindsTo` dependency *is* a
valid start request — so it activates the real target while
`RefuseManualStart=yes` still blocks a direct manual start. Do not
override `RefuseManualStart` to work around this; the supported target
already exists.

NixOS deliberately excludes Hyprland from its `fakeSession` wrapper,
which treats `Hyprland` as systemd-aware and expects the session to
establish the target itself (as UWSM does). Starting Hyprland directly
from a TTY bypasses that, so the session must do it.

`config/hypr/config/auto.lua` runs the start on `hyprland.start`, and
imports the session environment first so the portal loads the **Hyprland**
backend instead of falling back to GTK:

```lua
hl.on("hyprland.start", function ()
  hl.exec_cmd("systemctl --user import-environment XDG_CURRENT_DESKTOP XDG_SESSION_TYPE "
    .. "WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DISPLAY")
  hl.exec_cmd("systemctl --user start nixos-fake-graphical-session.target")
end)
```

The one declaration this needs is in
`modules/desktop/hyprland.nix`, supplying the request that the missing
`[Install]` section would otherwise provide:

```nix
systemd.user.targets.graphical-session.unitConfig.Wants = [
  "xdg-desktop-portal.service"
];
```

Verify:

```bash
systemctl --user is-active graphical-session.target xdg-desktop-portal.service
dbus-send --session --dest=org.freedesktop.DBus --print-reply \
  --type=method_call /org/freedesktop/DBus org.freedesktop.DBus.ListNames |
  grep org.freedesktop.portal.Desktop
```

Both units report `active`, the bus lists the name, and the
`xdg-desktop-portal-hyprland` and `-gtk` backends run alongside it.

**Do not leave a hand-written drop-in in
`~/.config/systemd/user/graphical-session.target.d/`.** A user unit in
`~/.config/systemd/user` takes precedence over the identical unit in
`/etc/systemd/user`, so it silently shadows the one NixOS generates.
Remove it once the flake has been switched. Verify which file is in
effect:

```bash
systemctl --user cat graphical-session.target | grep -i 'override\|drop'
```

**The session does not run under UWSM even though `withUWSM = true`** in
`modules/desktop/hyprland.nix`. No UWSM variable is present in the
`systemd --user` environment, and the Hyprland process is a direct child
of the tty rather than of `uwsm`. Launching the session as
`uwsm app -- Hyprland` is the supported route, and UWSM would then
establish the graphical session itself — which may remove the need for
the handler in `auto.lua` entirely. This has not been tested.

## Helium loads no page, and the browse extension stays offline

**Symptoms.** Helium loads nothing: every address, even `google.com` or
`127.0.0.1`, stays on a spinning tab with an empty title. The browse
extension reports `paired-offline` even though its relay runs
(`browse status` says `Relay: running`), and other applications on the
machine have internet access.

**Cause: the cookie store waits forever on the Secret Service.** Every
navigation and every WebSocket handshake touches cookies. The cookie
store asks the Secret Service (`org.freedesktop.secrets`) for the key
that encrypts its database, and that call never returns. One cause
explains both symptoms: the browse extension reaches its relay
(`ws://127.0.0.1:19988`) over a WebSocket, which hangs as well.

Evidence that rules out DNS, proxy, sandbox and profile problems:

- A netlog (`--log-net-log`) shows `URL_REQUEST_START_JOB` for the
  navigation with no host resolver and no socket events. The request
  never reaches DNS.
- An in-page `fetch` works with the default credentials mode or
  `credentials: 'omit'`, and hangs with `credentials: 'include'`:
  only requests that read cookies hang.
- `Network.getCookies` over the DevTools protocol hangs as well.
- `--no-proxy-server`, `--no-sandbox`, `--host-resolver-rules` and a
  fresh profile change nothing, and Helium 0.23.1.1 behaves the same.
  It is not a proxy, a sandbox, a DNS or a profile problem.
- `dbus-run-session -- helium ...` loads pages: with no Secret Service
  on the bus, the cookie store does not wait.

**Which service.** On this machine `oo7-daemon` owns
`org.freedesktop.secrets`:

```bash
busctl --user call org.freedesktop.DBus /org/freedesktop/DBus \
  org.freedesktop.DBus GetNameOwner s org.freedesktop.secrets
busctl --user status :1.<n>     # prints Comm=oo7-daemon
```

`ksecretd` (KWallet) runs too, but it does not own the name, so it is
not the service that hangs. The hang is most likely a locked oo7
collection that waits for an unlock prompt nobody shows.

**Workaround.** Launch Helium with `--password-store=basic`. The cookie
store then uses a fixed key and never asks the Secret Service. The
tradeoff: saved cookies and passwords are unencrypted on disk.

A user desktop entry overrides the system one, with the flag on every
`Exec` line (normal, new window, incognito):

```
~/.local/share/applications/helium.desktop
```

Its `Exec` lines call `/run/current-system/sw/bin/helium`, not a Nix
store path, so they survive system updates. A launch from a keybind or
a terminal bypasses the desktop entry; add the flag there too if used.

**Proper fix.** `configuration.nix` sets `services.oo7.enable = true`.
That enables the daemon wrapper and adds `pam_oo7` to the `login`
PAM stack, and the SDDM stack sub-stacks `login`, so a display-manager
login unlocks the keyring too. A restart of `oo7-daemon` (a system
switch does this) locks the collection again until the next login.
Unlock the running session without logging out:

```bash
oo7-cli list-collections      # login must show (unlocked)
oo7-cli unlock -c login       # prompts for the keyring password
```

The keyring password must match the login password for the PAM unlock
to work. Change it with `oo7-cli change-secret` if it differs. Delete
the desktop override once the default launch works again.

## Rollback

```bash
sudo nixos-rebuild switch --rollback
```

The command reverts system and home configuration together. Both
live in the same generation.
