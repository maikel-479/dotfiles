# See docs/system/flake.md.
{
  description = "System configuration";

  nixConfig = {
    extra-substituters = [
      "https://zed.cachix.org"
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    extra-trusted-public-keys = [
      "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zed.url = "github:zed-industries/zed";
    # Darkly Qt style for Plasma; used by modules/desktop/plasma.nix.
    # inputs.nixpkgs.follows is required: without it Darkly pins its own
    # nixpkgs, which flake.lock had stuck on a March 2025 revision
    # (5e5402ecbcb2). That built darkly6.so against Qt 6.8.2 while this
    # system runs Qt 6.11.2, and Qt6 plugins are locked to the Qt minor
    # they were compiled against, so the style could never load and any
    # app that selected it aborted. Following the system nixpkgs keeps
    # Darkly on the same Qt/KF6 as Plasma.
    darkly = {
      url = "github:Bali10050/Darkly";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Noctalia desktop stack: shell + Umbriel compositor (consumed by
    # modules/desktop/noctalia.nix). Both track their `cachix` branch,
    # which always points at the latest commit CI has already cached.
    # Deliberately no `inputs.nixpkgs.follows`: overriding either flake's
    # nixpkgs changes its derivation hashes, turning every cache hit into
    # a local compile.
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel/cachix";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    toofan = {
      url = "github:vyrx-dev/toofan";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Rex (Superlogical's terminal multiplexer): server + CLI shipped as a
    # release binary, so the channel's own nixpkgs pin is acceptable.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
    };
    # Rio terminal built from upstream. No nixpkgs.follows so CI-built
    # binaries from rioterm.cachix.org (declared in Rio's flake) remain
    # cache hits instead of being rebuilt locally.
    rio = {
      url = "github:raphamorim/rio";
    };
    spotatui.url = "github:LargeModGames/spotatui";
  };

  outputs =
    {
      self,
      stylix,
      nixpkgs,
      home-manager,
      zen-browser,
      helium-flake,
      ...
    }@inputs:
    {
      nixosConfigurations.volundr = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          stylix.nixosModules.stylix
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                inputs.rex.homeManagerModules.default
                inputs.zen-browser.homeModules.beta
                # Writes ~/.config/umbriel/config.toml (see home.nix).
                inputs.umbriel.homeModules.default
              ];
              # Zen writes ~/.gtkrc-2.0 on every run, and Home Manager
              # refuses to overwrite a file it did not create. With only
              # backupFileExtension set, the first activation moved that
              # file to *.backup and every later activation then failed
              # because the backup already existed. backupCommand replaces
              # the move with a no-op, so activation always succeeds.
              # Managed sources live in git, so no backup is needed.
              backupCommand = "true";
              extraSpecialArgs = { inherit inputs; };
              users.maikel = import ./home.nix;
            };
          }
        ];
      };
    };
}
