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

## Inputs

`nixpkgs` (`nixos-unstable`), `zed`, `zen-browser` (follows
`nixpkgs`+`home-manager`), `quickshell` (upstream HEAD — nixpkgs lags;
follows `nixpkgs`), `home-manager` (follows `nixpkgs`).

## Outputs

`nixosConfigurations.volundr` (`x86_64-linux`, `specialArgs.inputs`).
Modules: `./configuration.nix` + Home Manager module with
`useGlobalPkgs`/`useUserPackages` (see `docs/packages.md`),
`sharedModules` (Zen beta), `users.maikel = import ./home.nix`,
`extraSpecialArgs.inputs`. First activation moves aside unmanaged files
(`.bashrc`, nushell `config.nu`) — without `backupFileExtension =
"backup"` Home Manager refuses to overwrite them (see
`docs/troubleshooting.md`).
