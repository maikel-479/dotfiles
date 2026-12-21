{ config, ... }:
let
  name = "maikel";
  repository = "/home/${name}/.config/system";
  live = path: config.lib.file.mkOutOfStoreSymlink "${repository}/${path}";
in
{
  home = {
    username = name;
    homeDirectory = "/home/${name}";
    stateVersion = "26.05";
    file = {
      ".bashrc".source = live "config/global/bashrc";
    };
    sessionVariables = {
      EDITOR = "zed";
      CC = "clang";
      CXX = "clang++";
      OLLAMA_MODELS = "/data/models/ollama";
      HF_HOME = "/data/models/huggingface";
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
    # Plasma pulls this in from plasma-workspace.target even without a PAM
    # hook. Mask it so KWallet is never unlocked behind oo7's back.
    "systemd/user/plasma-kwallet-pam.service".source = config.lib.file.mkOutOfStoreSymlink "/dev/null";
    "hypr".source = live "config/hypr";
    "gtk-3.0/gtk.css".force = true;
    "gtk-4.0/gtk.css".force = true;
    "nushell/config.nu".source = live "config/nushell/config.nu";
    "nushell/env.nu".source = live "config/nushell/env.nu";
    "starship.toml".source = live "config/starship.toml";
    "git/config".source = live "config/git/config";
    "git/github".source = live "config/git/github";
    "git/tangled".source = live "config/git/tangled";
    "git/gitmessage.txt".source = live "config/git/gitmessage.txt";

    # COSMIC: pinned subset. COSMIC Settings writes these files at runtime;
    # as live links, GUI changes land in the repo.
    "cosmic/com.system76.CosmicComp/v1/xkb_config".source = live "config/cosmic/comp/xkb_config";
    "cosmic/com.system76.CosmicComp/v1/input_touchpad".source =
      live "config/cosmic/comp/input_touchpad";
    "cosmic/com.system76.CosmicBackground/v1/all".source = live "config/cosmic/background/all";
    "cosmic/com.system76.CosmicBackground/v1/output.eDP-2".source =
      live "config/cosmic/background/output.eDP-2";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v2/accent".source =
      live "config/cosmic/theme/Dark.Builder/v2/accent";
    "cosmic/com.system76.CosmicTheme.Dark.Builder/v2/window_hint".source =
      live "config/cosmic/theme/Dark.Builder/v2/window_hint";
    # The imported appearance, kept for COSMIC Settings' theme import.
    "cosmic/themes/catppuccin-mocha-blue+round.ron".source =
      live "config/cosmic/themes/catppuccin-mocha-blue+round.ron";
    "cosmic/com.system76.CosmicTheme.Dark/v2/accent".source = live "config/cosmic/theme/Dark/v2/accent";
    "cosmic/com.system76.CosmicTheme.Dark/v2/accent_button".source =
      live "config/cosmic/theme/Dark/v2/accent_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/background".source =
      live "config/cosmic/theme/Dark/v2/background";
    "cosmic/com.system76.CosmicTheme.Dark/v2/button".source = live "config/cosmic/theme/Dark/v2/button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/destructive".source =
      live "config/cosmic/theme/Dark/v2/destructive";
    "cosmic/com.system76.CosmicTheme.Dark/v2/destructive_button".source =
      live "config/cosmic/theme/Dark/v2/destructive_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/icon_button".source =
      live "config/cosmic/theme/Dark/v2/icon_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/link_button".source =
      live "config/cosmic/theme/Dark/v2/link_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/list_button".source =
      live "config/cosmic/theme/Dark/v2/list_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/palette".source =
      live "config/cosmic/theme/Dark/v2/palette";
    "cosmic/com.system76.CosmicTheme.Dark/v2/primary".source =
      live "config/cosmic/theme/Dark/v2/primary";
    "cosmic/com.system76.CosmicTheme.Dark/v2/secondary".source =
      live "config/cosmic/theme/Dark/v2/secondary";
    "cosmic/com.system76.CosmicTheme.Dark/v2/success".source =
      live "config/cosmic/theme/Dark/v2/success";
    "cosmic/com.system76.CosmicTheme.Dark/v2/success_button".source =
      live "config/cosmic/theme/Dark/v2/success_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/text_button".source =
      live "config/cosmic/theme/Dark/v2/text_button";
    "cosmic/com.system76.CosmicTheme.Dark/v2/transparent_background".source =
      live "config/cosmic/theme/Dark/v2/transparent_background";
    "cosmic/com.system76.CosmicTheme.Dark/v2/transparent_primary".source =
      live "config/cosmic/theme/Dark/v2/transparent_primary";
    "cosmic/com.system76.CosmicTheme.Dark/v2/transparent_secondary".source =
      live "config/cosmic/theme/Dark/v2/transparent_secondary";
    "cosmic/com.system76.CosmicTheme.Dark/v2/warning".source =
      live "config/cosmic/theme/Dark/v2/warning";
    "cosmic/com.system76.CosmicTheme.Dark/v2/warning_button".source =
      live "config/cosmic/theme/Dark/v2/warning_button";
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
