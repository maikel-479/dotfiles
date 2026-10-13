{
  description = "System configuration";

  # Nix only reads nixConfig from the flake you invoke, never from its
  # inputs. Zed's flake declares its own binary cache, but that declaration
  # is silently ignored -- so we must repeat it here, otherwise Nix compiles
  # Zed from source (hundreds of Rust crates) instead of downloading a
  # prebuilt binary.
  #
  # Trusting a substituter means Nix will fetch and execute binaries from
  # that server. This key is Zed's official published cache; remove both
  # lines if you would rather build from source.
  nixConfig = {
    extra-substituters = [ "https://zed.cachix.org" ];
    extra-trusted-public-keys = [ "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zed.url = "github:zed-industries/zed";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      nixosConfigurations.volundr = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [ inputs.zen-browser.homeModules.beta ];
              # First activation moves aside files that Home Manager
              # did not create (.bashrc, nushell config.nu): it refuses
              # to overwrite them without this.
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
              users.maikel = import ./home.nix;
            };
          }
        ];
      };
    };
}
