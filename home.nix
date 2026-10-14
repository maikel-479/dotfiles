# See docs/system/home.md.
{ config, ... }:

{
  home.username = "maikel";
  home.homeDirectory = "/home/maikel";

  home.stateVersion = "26.05";

  home.file = {
    # ".config/nvim" = {
    #   source = ./files/nvim;
    # };
  };

  xdg.configFile."hypr".source =
    config.lib.file.mkOutOfStoreSymlink "/home/maikel/.config/system/config/hypr";

  home.sessionVariables = {
    EDITOR = "zed";
  };

  programs.home-manager.enable = true;
}
