# System configuration

Source: `configuration.nix`. Ref: `configuration.nix(5)`,
https://search.nixos.org/options, `nixos-help`. Full option index in
`docs/overview.md`; packages in `docs/packages.md`; rebuild/rollback in
`docs/rebuilding.md`; caches/trust/LFS in `docs/troubleshooting.md`.

## Imports

Hardware scan, `modules/stylix.nix`, `pkgs.nix`, desktops
(`plasma`, `hyprland`, `cosmic` and `noctalia`/Umbriel active; `gnome`
present but inactive), `nvidia`,
`zed`, `zen-browser`, `dev`. See `docs/system/desktop.md`,
`docs/system/apps.md`, `docs/system/nvidia.md`,
[docs/system/dev.md](dev.md).

## Boot, networking, locale

- GRUB (EFI, `nodev`, os-prober) + EFI variables; `configurationLimit 10`.
  `boot.extraModprobeConfig` forces `kvm_intel nested=1` for the libvirt
  stack below.
- Kernel: `pkgs.linuxPackages_cachyos` from the Chaotic Nyx overlay.
- Host `volundr`. Wi-Fi via NetworkManager with wpa_supplicant backend;
  nixpkgs enables `networking.wireless` itself for this (manages nothing,
  no conflict). Only set `networking.wireless.networks` alongside
  NetworkManager for unmanaged interfaces, else evaluation fails. No
  proxy settings are enabled in this file (the commented template was
  removed); add them here when needed. `networkmanager.enable = true`.
- Time `Africa/Lagos`. Locale `en_US.UTF-8` + `C.UTF-8`;
  per-category `LC_*` overrides in `extraLocaleSettings`.
  `en_US.UTF-8` all the way — no `en_NG`. Plasma had written
  `LANG=en_NG` into `~/.config/plasma-localerc`, and that per-user
  override beats `/etc/locale.conf` for every session, so every process
  warned with `cannot change locale (en_NG): No such file or directory`.
  The `en_NG/UTF-8` archive entry did not even load: `setlocale(LC_ALL,
  "en_NG")` failed with ENOENT although the name was in the archive.
  `plasma-localerc` and `user-dirs.locale` are both set to `en_US.UTF-8`;
  a Plasma session started before that change still carries `LANG=en_NG`
  until logout.

## Hardware and desktop services

X11 enabled (safe to disable on Wayland-only), console follows XKB,
CUPS printing, Bluetooth (+ `blueman` for KDE tray), PipeWire
(ALSA incl. 32-bit, Pulse; JACK is not enabled), libinput touchpad.
Libvirtd VM stack: `qemu_kvm`, `runAsRoot`, `swtpm` (emulates TPM 2.0 —
needed for a Windows 11 VM) + `programs.virt-manager`; `maikel` is in
the `libvirtd` and `kvm` groups. Docker is enabled for local
container workflows (e.g. `act` against a local daemon) and `maikel` is
in the `docker` group. Cloudflare WARP is enabled via
`services.cloudflare-warp`.

## Shells, user, tools

- `environment.shells = [ nushell bash ]` — the list tools consult.
- `GIT_LFS_SKIP_SMUDGE = 1` via `environment.variables`: Zed's
  `livekit-rust-sdks` tracks `.wav` example assets via Git LFS and Nix's
  git fetcher (which ignores `~/.gitconfig`) invokes the smudge during
  evaluation — must be an env var. See troubleshooting `git-lfs`.
- User `maikel` (`Ademuyiwa Afolabi`), login shell bash. Non-POSIX login
  shells break Plasma-after-SDDM startup, `ssh host command`, and tooling
  — Nushell is interactive-only (`programs.nushell.enable`). See
  `docs/shell.md`.
- `programs.firefox.enable`, `allowUnfree = true`, Nix impl `lix`
  (overlay re-exports `nixpkgs-review`, `nix-eval-jobs`,
  `nix-fast-build`, `colmena` from `lixPackageSets.stable`),
  `experimental-features = [ nix-command flakes ]`,
  `accept-flake-config = true` (silences substituter prompts).
- First `nixpkgs.overlays` entry is `inputs.helium-flake.overlays.default`,
  which exposes `pkgs.helium` (installed in `pkgs.nix`). `helium` is not
  in nixpkgs; without the overlay the systemPackages list fails to
  evaluate.

## Build tuning, swap, GC

- `trusted-users = [ maikel ]` (concatenates with default `[ root ]` —
  don't repeat `root`): without it the Zed cache is silently dropped for
  non-sudo builds and Zed compiles from source.
- `max-jobs 4`, `cores 4` for 16c/16GB: `auto` (= 16) OOMs heavy builds.
- 16 GB `/swapfile` safety net; `vm.swappiness = 10` (kernel default
  is 60) so anonymous pages are not paged out while RAM sits free.
  `nix-ld` enabled with common graphics/font libraries (`freetype`,
  `fontconfig`, Wayland/X/GL/Vulkan/ALSA, `stdenv.cc.cc.lib`) for
  unpackaged binaries. GC weekly, `--delete-older-than 14d`
  (generations stay rollbackable).

## Storage layout and `/data`

Disk `nvme0n1` (954G): p1 EFI (`/boot`), p2 root ext4 (`/`), p3
Microsoft reserved, p4 Windows (NTFS), p5 `/home` ext4 (238G), p6/p7
Windows recovery. Windows is kept for gaming, so root cannot grow past
p4 and `/home` cannot reach root's free space.

`/data` is **not a mount point**: it is a plain directory on the root
filesystem, owned by `maikel:users`. It holds large, disposable data so
the smaller home partition stays free for code:

| Path | Contents | Configured by |
|---|---|---|
| `/data/cargo-target` | Cargo build artifacts | `[build] target-dir` in `~/.cargo/config.toml` |
| `/data/models/ollama` | Ollama model store | `OLLAMA_MODELS` in `home.nix` |
| `/data/models/huggingface` | Hugging Face hub/datasets cache | `HF_HOME` in `home.nix` |
| `/data/models/lmstudio` | LM Studio models | LM Studio setting (My Models → Change) |

Everything here is redownloadable, so none of it is backed up. Prune
with `cargo sweep -t 14 /data/cargo-target`, `ollama rm <model>`, or by
deleting models in the app.

History: p5 used to be mounted at `/data` (label `videos`); after the
`/home` migration its content lives at `/home/maikel/Videos`. The empty
`/data/Videos` left on root can be removed.

## Optional settings (not enabled)

`programs.mtr`, `programs.gnupg.agent` (with SSH support), the OpenSSH
daemon, firewall port rules / `firewall.enable = false`, and
`system.copySystemConfiguration` are not configured. The commented
templates were removed; add the relevant options here if needed.

## State version

`system.stateVersion = "26.05"`: records the release this machine was
installed against for data-compat (databases etc.). Never change after
install — it does not upgrade the system (see the upgrading manual) and a
lower value does not mean unsupported. See `man configuration.nix`.
