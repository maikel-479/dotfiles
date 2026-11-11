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

    # The image must live inside this flake and be git-tracked: Stylix
    # consumes it as a derivation input, and pure eval forbids reading
    # absolute paths outside the tree.
    image = ../assets/wallpapers/midway.jpg;
    imageScalingMode = "fill";

    # Monochrome palette sampled from midway.jpg: near-black backdrop,
    # charcoal ribbon, silver highlights. The image contains no chroma, so
    # every slot is neutral grey; accents (base08-0F) are separated purely
    # by lightness so syntax highlighting remains readable.
    base16Scheme = {
      base00 = "101010"; # backdrop black (default bg)
      base01 = "181818"; # charcoal shadow (lighter bg)
      base02 = "262626"; # deep grey (selection bg)
      base03 = "525252"; # mid grey (comments, secondary text)
      base04 = "8a8a8a"; # grey (dark fg)
      base05 = "b6b6b6"; # soft silver (default fg)
      base06 = "d4d4d4"; # pale silver (light fg)
      base07 = "f2f2f2"; # brightest highlight (brightest fg)
      base08 = "9e9e9e"; # red slot, dim silver
      base09 = "8c8c8c"; # orange slot, darker silver
      base0A = "b8b8b8"; # yellow slot, mid bright
      base0B = "a6a6a6"; # green slot, mid
      base0C = "969696"; # cyan slot, mid dark
      base0D = "909090"; # blue slot, darker
      base0E = "aaaaaa"; # magenta slot
      base0F = "808080"; # brown slot, darkest accent
    };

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
