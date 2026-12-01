{ inputs, pkgs, ... }:
{
  home-manager.users.maikel.disabledModules = [
    "${inputs.stylix}/modules/wayprompt/hm.nix"
  ];

  stylix = {
    enable = true;
    polarity = "dark";

    image = ../assets/wallpapers/midway.jpg;
    imageScalingMode = "fill";

    base16Scheme = {
      base00 = "101010";
      base01 = "181818";
      base02 = "262626";
      base03 = "525252";
      base04 = "8a8a8a";
      base05 = "b6b6b6";
      base06 = "d4d4d4";
      base07 = "f2f2f2";
      base08 = "9e9e9e";
      base09 = "8c8c8c";
      base0A = "b8b8b8";
      base0B = "a6a6a6";
      base0C = "969696";
      base0D = "909090";
      base0E = "aaaaaa";
      base0F = "808080";
    };

    opacity.terminal = 0.75;

    cursor = {
      package = pkgs.bibata-cursors-translucent;
      name = "Bibata_Ghost";
      size = 24;
    };

    fonts = {
      serif = {
        package = pkgs.source-serif;
        name = "Source Serif";
      };

      sansSerif = {
        package = pkgs.geist-font;
        name = "Geist Sans";
      };

      monospace = {
        package = pkgs.paper-mono;
        name = "Paper Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-monochrome-emoji;
        name = "Noto Emoji";
      };
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.lilex
    nerd-fonts.geist-mono
  ];
}
