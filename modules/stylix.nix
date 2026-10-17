{ pkgs, ... }:
{
  stylix = {
    enable = true;
    polarity = "dark"; # "either"/"dark"/"light"

    # The qt target is left at its default (autoEnable). The rofi font
    # option was renamed upstream: see programs.rofi.settings.font.
    # This warning is expected and harmless:
    #   stylix: qt: `config.stylix.targets.qt.platform` other than 'qtct'
    #   are currently unsupported: kde.
    # Stylix only understands "qtct" (docs: options/modules/qt.html),
    # so the value cannot be changed to silence it.

    # image = /home/maikel/Pictures/Wallpapers/catppuccin-mocha.svg;
    imageScalingMode = "fill";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

    # NOTE: do not set `targets.qt.enable = false` here.
    # Stylix gates its desktop auto-detection behind that option
    # (stylix/mk-target.nix: `lib.mkIf (config.stylix.enable && cfg.enable)`).
    # Disabling it leaves `platform` at the "qtct" default, which resolves to
    # the Kvantum style and blanks Plasma: KWin and plasmashell abort with
    # `module "kvantum" is not installed`.
    # Override `targets.qt.platform` instead if the detected value is wrong.
    # targets.rofi.enable = false;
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
  # slots above), so extra Nerd Font builds go through the NixOS option.
  # Zed's `buffer_font_family` is "Lilex Nerd Font Mono"; `monospace` above
  # already installs geist-mono.
  fonts.packages = with pkgs; [
    nerd-fonts.lilex
  ];
}
