# See docs/system/apps.md.
{ config, ... }:
let
  name = "maikel";
in
{
  imports = [
    ./pkgs.nix
    ./modules/dev.nix
    ./modules/stylix.nix
    ./modules/zed.nix
    ./modules/zen-browser.nix
  ];

  home = {
    username = name;
    homeDirectory = "/home/${name}";
    stateVersion = "26.05";
    file.".bashrc".source = ../config/bash/bashrc;
    sessionVariables = {
      EDITOR = "zed";
      CC = "clang";
      CXX = "clang++";
    };
  };

  # Stylix theming for Zen is off. It wrote chrome/userChrome.css and
  # chrome/userContent.css into the profile, overriding Zen's own
  # chrome. Zen ships its own mods for this; the Sine engine handles
  # userChrome under chrome/sine-mods/ instead.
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
    "nushell/config.nu".source = ../config/nushell/config.nu;
    "nushell/env.nu".source = ../config/nushell/env.nu;
    "starship.toml".source = ../config/starship.toml;
    "git/config".source = ../config/git/config;
    "git/commit-template.txt".source = ../config/git/commit-template.txt;
  };

  # Rex (Superlogical's terminal multiplexer). Runs a personal server as a
  # systemd user service ("systemctl --user start rex" to restart after
  # "rex server stop"). The service stops at logout, ending its sessions;
  # run "loginctl enable-linger" once to keep it alive while logged out.
  # This needs systemd, i.e. Linux — a rebootless service manager like s6
  # or runit will keep the binary from programs.rex but not the service.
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

  programs = {
    home-manager.enable = true;
    # `programs.git` is intentionally off: enabling it makes Home Manager
    # write its own ~/.config/git/config, which would collide with the
    # managed file above. Git itself comes from home/pkgs.nix.
    # starship.enable = true;
  };
}
