{ pkgs, ... }:
{
  stylix = {
    enable = true;
    polarity = "dark"; # "either"/"dark"/"light"

    # Base16 port of maikel's own Hadal theme set for Zed
    # (github.com/maikel-479/hadal, MIT). All four variants live in
    # ../themes/; Midnight is active here, flip in one line to Deep,
    # Twilight or Shallows.
    #
    # base16 has no alpha channel by design. Hadal's signature
    # translucency comes from the app/compositor layer — in Zed through
    # background.appearance = "blurred" — and is matched everywhere else
    # by stylix.opacity below.
    base16Scheme = ../themes/hadal-midnight.yaml;

    # Hadal marks its window layer at 90% opacity (hex alpha E6) with the
    # terminal surface fully transparent over a blurred base. Anything
    # stylix drives sits at the same depth: kitty and ghostty through
    # opacity.terminal, notification/overlay surfaces through popups.
    opacity.terminal = 0.9;
    opacity.popups = 0.9;

    # BreezeX (package from flake.nix's overlay, ful1e5/BreezeX_Cursor).
    # All four variants are installed to share/icons, so switching the
    # cutover name is a one-liner: BreezeX-Dark/-Light/-Black/-White.
    cursor = {
      package = pkgs.breezex-cursor;
      name = "BreezeX-Dark";
      size = 24;
    };

    fonts = {
      # Geist by Vercel — the 1.9.0 package (pinned in flake.nix's
      # overlay) ships Geist (sans), Geist Serif, Geist Mono AND Geist
      # Pixel from the same source archive.
      serif = {
        package = pkgs.geist-font;
        name = "Geist Serif";
      };

      sansSerif = {
        package = pkgs.geist-font;
        name = "Geist";
      };

      monospace = {
        # Nerd Font build: the plain `Geist Mono` in the same geist-font
        # package has no Powerline/glyph codepoints, so starship's
        # `nf-cod-terminal_bash` and `nf-linux-nixos` symbols (and
        # kitty's `GeistMono Nerd Font Mono` request) render as tofu
        # boxes.
        package = pkgs.nerd-fonts.geist-mono;
        name = "GeistMono Nerd Font Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-monochrome-emoji;
        name = "Noto Emoji";
      };
    };

    # Geist Pixel rides along inside the same package in the slots above
    # — nothing to install separately; point anything with a pixel
    # aesthetic at `Geist Pixel` when it comes up. (No stylix slot wants
    # it today.)
  };

  # `stylix.fonts.packages` is read-only (stylix derives it from the four
  # slots above), so extra Nerd Font builds go through home.packages.
  # Zed's `buffer_font_family` is "Lilex Nerd Font Mono"; `monospace`
  # above already installs geist-mono.
  # `stylix.fonts.packages` is read-only (stylix derives it from the four
  # slots above), so extras go through home.packages. Two groups here:
  #   - extra Nerd Font builds: Zed's `buffer_font_family` is "Lilex Nerd
  #     Font Mono"; `monospace` above already installs geist-mono.
  #   - Peano by Corca — the math typeface (900+ glyphs across
  #     U+2200/U+2A00 math operators, U+2100 letterlike, U+1D400 math
  #     alphanumerics; designed on Geist, so it sits naturally next to
  #     the slots above). Stylix has no "math" slot: this installs it
  #     for fontconfig, so any math consumer (Corca, LibreOffice,
  #     document previews) can select "Peano" by name.
  home.packages = with pkgs; [
    nerd-fonts.lilex
    peano-font
  ];
}
