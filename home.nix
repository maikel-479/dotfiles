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
      ".bashrc".source = ./config/global/bashrc;
    };
    sessionVariables = {
      EDITOR = "zed";
      CC = "clang";
      CXX = "clang++";
    };
  };

  stylix.targets = {
    zen-browser = {
      enable = false;
      profileNames = [ ];
    };
    rofi.enable = false;
    qt = {
      enable = false;
      platform = "qtct";
    };
  };

  xdg.configFile = {
    "hypr".source = config.lib.file.mkOutOfStoreSymlink "/home/${name}/.config/system/config/hypr";
    "nushell/config.nu".source = ./config/nushell/config.nu;
    "nushell/env.nu".source = ./config/nushell/env.nu;
    "starship.toml".source = ./config/starship.toml;
    "git/config".source = ./config/git/config;
    "git/commit-template.txt".source = ./config/git/commit-template.txt;
  };

  programs.rex.enable = true;
  services.rex.enable = true;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = "no";
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };
  };

  programs.umbriel = {
    enable = true;
    settings = {
      general.autostart = [ "noctalia" ];
    };
  };

  programs = {
    home-manager.enable = true;
  };
}
