# See docs/system/home.md.
{ config, ... }:
let
  name = "maikel";
in
{
  home = {
    username = name;
    homeDirectory = "/home/${name}";
    stateVersion = "26.05";
    file = {
      # ".config/nvim" = {
      #   source = ./files/nvim;
      # };
      ".bashrc".source = ./config/global/bashrc;
    };
    sessionVariables = {
      EDITOR = "zed";
    };
  };

  # Stylix theming for Zen is off. It wrote chrome/userChrome.css and
  # chrome/userContent.css into the profile, overriding Zen's own
  # chrome. Zen ships its own mods for this; the Sine engine handles
  # userChrome under chrome/sine-mods/ instead.
  stylix.targets.zen-browser = {
    enable = false;
    profileNames = [ ];
  };

  xdg.configFile = {
    "hypr".source = config.lib.file.mkOutOfStoreSymlink "/home/${name}/.config/system/config/hypr";
    "nushell/config.nu".source = ./config/nushell/config.nu;
    "nushell/env.nu".source = ./config/nushell/env.nu;
    "starship.toml".source = ./config/starship.toml;
  };

  programs = {
    home-manager.enable = true;
    # starship.enable = true;
  };
}
