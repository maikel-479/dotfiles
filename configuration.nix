# See docs/system/configuration.md.
{
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/fonts.nix
    ./pkgs.nix
    ./modules/desktop/plasma.nix
    ./modules/desktop/hyprland.nix
    ./modules/desktop/nvidia.nix
    ./modules/zed.nix
    ./modules/zen-browser.nix
    ./modules/command/nushell.nix
    ./modules/command/bash.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "volundr";
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  networking.networkmanager.enable = true;

  time.timeZone = "Africa/Lagos";

  i18n = {
    defaultLocale = "en_US.UTF-8";

    extraLocales = [
      "en_NG/UTF-8"
      "C.UTF-8/UTF-8"
    ];

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  services.xserver.enable = true;

  console.useXkbConfig = true;

  services.printing.enable = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  services.blueman.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # jack.enable = true;
  };

  services.libinput.enable = true;

  environment.shells = with pkgs; [
    nushell
    bash
  ];

  environment.variables.GIT_LFS_SKIP_SMUDGE = "1";

  users.users."maikel" = {
    isNormalUser = true;
    description = "Ademuyiwa Afolabi";
    shell = pkgs.bash;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  programs.firefox.enable = true;

  programs.nushell.enable = true;

  nixpkgs.config.allowUnfree = true;

  nix.package = pkgs.lix;

  nixpkgs.overlays = [
    (final: prev: {
      inherit (prev.lixPackageSets.stable)
        nixpkgs-review
        nix-eval-jobs
        nix-fast-build
        colmena
        ;
    })
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.accept-flake-config = true;

  nix.settings.trusted-users = [ "maikel" ];

  nix.settings.max-jobs = 4;
  nix.settings.cores = 4;

  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ];

  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  programs.nix-ld.enable = true;

  boot.loader.systemd-boot.configurationLimit = 10;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # services.openssh.enable = true;

  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # networking.firewall.enable = false;

  # system.copySystemConfiguration = true;

  system.stateVersion = "26.05";

}
