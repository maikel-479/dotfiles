# Flake

Source: `flake.nix`. Locks in `flake.lock` (commit it, never hand-edit).

## Binary cache (`nixConfig`)

Nix reads `nixConfig` from the invoked flake only, never from its inputs.
Zed's flake declares its own cache, but that declaration is silently
ignored — so it is repeated here, otherwise Nix compiles Zed from source
(hundreds of Rust crates) instead of downloading a prebuilt binary.
Trusting a substituter means fetching and executing binaries from that
server. This key is Zed's official published cache; remove both lines to
build from source. See `docs/troubleshooting.md` (stalls / compiles from
source, substituter prompts).

```nix
extra-substituters = [ "https://zed.cachix.org" ];
extra-trusted-public-keys = [ "zed.cachix.org-1:…" ];
```

The Noctalia caches (`noctalia.cachix.org`, `umbriel.cachix.org`) work
the same way and are declared alongside Zed's. Unlike the Zed package,
their flakes are also the module sources, so the cache only matches
when the flakes keep their own nixpkgs pin — see Inputs below.

## Inputs

`nixpkgs` (`nixos-unstable`). Everything else follows it except `zed`,
`spotatui`, `noctalia`, `umbriel`, and `chaotic`: `zen-browser` (also follows
`home-manager`), `charmbracelet`, `darkly`, `helium-flake`, `quickshell`
(upstream HEAD — nixpkgs lags), `home-manager`, `stylix`, `toofan`. `darkly` follows nixpkgs
because Qt6 plugins are locked to the Qt minor they were built against: a
stale pin built `darkly6.so` for Qt 6.8.2 while the system runs 6.11.2, so
the style could never load and apps selecting it aborted. `rex` fetches a
release tarball and pins its own nixpkgs — acceptable, server + CLI
ship as release binaries. `noctalia` and `umbriel` track their `cachix`
branches with their own nixpkgs pin: the derivation hashes then match
the prebuilt binaries on their Cachix caches, while a `follows` would
guarantee local compiles (see `docs/system/desktop.md`, Noctalia
section).

`chaotic` tracks `chaotic-cx/nyx` (`nyxpkgs-unstable`) and keeps its
own nixpkgs pin. The system imports `nyx-cache`, `nyx-overlay`, and
`nyx-registry` from it, which provides the Chaotic binary cache and
exposes packages/kernels such as `linuxPackages_cachyos` and
`lan-mouse_git`.

`charmbracelet` tracks `charmbracelet/nur` and follows `nixpkgs`. It is
the Crush CLI source: nixpkgs receives Crush releases late, while
Charm's NUR repository publishes each release first (see
`docs/system/apps.md`).

## Outputs

`nixosConfigurations.volundr` (`x86_64-linux`, `specialArgs.inputs`).
Modules: `stylix.nixosModules.stylix`, `./configuration.nix`, Chaotic
Nyx modules (`nyx-cache`, `nyx-overlay`, `nyx-registry`) + Home
Manager module with
`useGlobalPkgs`/`useUserPackages` (see `docs/packages.md`),
`sharedModules` (Rex, Zen beta, Umbriel), `users.maikel = import ./home.nix`,
`extraSpecialArgs.inputs`. Home Manager never clobbers unmanaged files;
`backupFileExtension` alone fails again on the next activation (Zen
rewrites `~/.gtkrc-2.0` on every run, and an existing `*.backup` blocks
the move), so `backupCommand = "true"` no-ops the move and links the
managed copy over (see `docs/troubleshooting.md`).
