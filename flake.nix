# Home Manager configuration, usable on any system with Nix installed —
# NixOS, another Linux distro, or WSL. There is no nixosConfiguration here:
# the NixOS system configuration lives on the `main` branch.
#
# Activate with:
#   nix run home-manager -- switch --flake ~/.config/system#maikel
# See README.md for the full bootstrap.
{
  description = "Home Manager configuration for systems with Nix";

  nixConfig = {
    extra-substituters = [ "https://zed.cachix.org" ];
    extra-trusted-public-keys = [ "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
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
    # Zed builds straight from its source; only the upstream binary cache
    # keeps the build from being hours long.
    zed.url = "github:zed-industries/zed";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      stylix,
      ...
    }@inputs:
    let
      # The systems this flake can be built on. home-manager switch from a
      # foreign platform needs a legacyPackages entry here; edit this let
      # when porting to a Mac or an ARM board, nothing else.
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        # NixOS branch set this in configuration.nix; the flake roots the
        # nixpkgs instantiation itself on this branch.
        config.allowUnfree = true; # Zed, github-copilot-cli
      };
    in
    {
      homeConfigurations.maikel = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs; };
        modules = [
          # The output was `homeManagerModules.stylix` before stylix 26.05;
          # the old name still aliases with a warning.
          stylix.homeModules.stylix
          # Rex and Zen provide their programs.* options as Home Manager
          # modules of their own flakes.
          inputs.rex.homeManagerModules.default
          inputs.zen-browser.homeModules.beta
          ./home/home.nix
        ];
      };
    };
}
