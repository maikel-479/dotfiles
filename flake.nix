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
    # Helium browser (`packages.helium`); `main` wires it as a NixOS
    # overlay, here it is consumed straight from `home/pkgs.nix`.
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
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
        overlays = [
          (final: prev: {
            # nixpkgs pins geist-font to 1.7.0, which ships only Geist and
            # Geist Mono. Vercel's set now has Geist Serif and Geist Pixel
            # too; track the current release in the same package. The
            # attribute is `srcs`, not `src`: the stdenv unpack walks the
            # `srcs` list and ignores `src` when both are set.
            geist-font = prev.geist-font.overrideAttrs (_: {
              version = "1.9.0";
              srcs = [
                (final.fetchzip {
                  name = "geist-font-1.9.0";
                  url = "https://github.com/vercel/geist-font/releases/download/v1.9.0/geist-font-v1.9.0.zip";
                  hash = "sha256-Crvvil/kltVHdTrUoWBgIfy7jO7BPFKs+8421iG09Jw=";
                })
              ];
            });

            # Peano (Corca's custom math typeface, v1.093, by Ilya Bozhko).
            # Distributed only through corca.app — there is no GitHub repo
            # or release file — but the site serves the complete font
            # (1400+ glyphs: U+2200/U+2A00 math operators, U+2100
            # letterlike, U+1D400 math alphanumerics; built on Geist) as a
            # self-hosted web asset, so pin it straight from there.
            # fontconfig cannot use woff2, so decompress to TTF here.
            peano-font = final.stdenvNoCC.mkDerivation {
              pname = "peano-font";
              version = "1.093";
              src = final.fetchurl {
                url = "https://corca.app/_next/static/media/0113f20292362053.p.woff2";
                hash = "sha256-cM8DvDg2rptcvVje38qAvi422g2nYFe0iqI/0udJNa0=";
              };
              nativeBuildInputs = [
                (final.python3.withPackages (ps: [ ps.fonttools ]))
              ];
              dontUnpack = true;
              dontConfigure = true;
              buildPhase = ''
                fonttools ttLib.woff2 decompress "$src" -o Peano.ttf
              '';
              installPhase = ''
                install -dm 0755 $out/share/fonts/truetype
                install -m 0644 Peano.ttf $out/share/fonts/truetype/
              '';
              meta = {
                description = "Corca's Peano mathematical typeface";
                homepage = "https://corca.app/doc/fM_F38yQxiRUYC8qi9Q_Z/peano-math-typeface";
                # Supplied without a license text (name-record license "NONE");
                # served publicly by corca.app but not under a free license.
                license = final.lib.licenses.unfree;
              };
            };

            # BreezeX (ful1e5's extended KDE cursor) — not in nixpkgs.
            # Packaged into Xcursor's expected layout for stylix.cursor:
            # share/icons/<BreezeX-{Dark,Light,Black,White}>.
            breezex-cursor = final.stdenvNoCC.mkDerivation {
              pname = "breezex-cursor";
              version = "2.0.1";
              src = final.fetchzip {
                name = "breezex-2.0.1";
                url = "https://github.com/ful1e5/BreezeX_Cursor/releases/download/v2.0.1/BreezeX.tar.xz";
                hash = "sha256-kq3Amh40QzLnLBzIC3kVMCtsB1ydUahnuY+Jounay4E=";
                stripRoot = false;
              };
              # Pin the cwd to the build root: without an explicit
              # sourceRoot stdenv auto-detects the copied fetchzip dir and
              # cds into it, which would leave the `cp` glob below empty.
              sourceRoot = ".";
              installPhase = ''
                install -dm 0755 $out/share/icons
                # The fetchzip output is a directory; stdenv copies it into
                # the build dir under its `name` above, so the variant
                # directories sit one level down — matching how nixpkgs'
                # apple-cursor prefixes its `cp` with the source folder.
                cp -r breezex-2.0.1/BreezeX-* $out/share/icons/
              '';
              meta = {
                description = "Extended KDE cursor theme by ful1e5";
                homepage = "https://github.com/ful1e5/BreezeX_Cursor";
                license = final.lib.licenses.gpl3;
              };
            };
          })
        ];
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
