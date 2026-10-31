{ pkgs, ... }:
{
  stylix = {
    enable = true;
    polarity = "dark"; # "either"/"dark"/"light"

    # image = /home/maikel/Pictures/Wallpapers/catppuccin-mocha.svg;
    imageScalingMode = "fill";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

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
        # Nerd Font build: the plain `geist-font` has no Powerline/glyph
        # codepoints, so starship's `nf-cod-terminal_bash` and `nf-linux-nixos`
        # symbols (and kitty's `GeistMono Nerd Font Mono` request) render as
        # tofu boxes.
        package = pkgs.nerd-fonts.geist-mono;
        name = "GeistMono Nerd Font Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-monochrome-emoji;
        name = "Noto Emoji";
      };
    };
  };

  # `stylix.fonts.packages` is read-only (stylix derives it from the four
  # slots above), so extra Nerd Font builds go through home.packages.
  # Zed's `buffer_font_family` is "Lilex Nerd Font Mono"; `monospace`
  # above already installs geist-mono.
  home.packages = with pkgs; [
    nerd-fonts.lilex
  ];
}
