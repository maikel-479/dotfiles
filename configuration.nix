# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./pkgs.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "volundr"; # Define your hostname.
  networking.wireless.enable = true; # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Africa/Lagos";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [
    "en_NG/UTF-8"
    "C.UTF-8/UTF-8"
  ];

  i18n.extraLocaleSettings = {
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

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11 (also used by SDDM; Plasma on Wayland uses its own
  # layout setting: System Settings -> Keyboard -> Layouts).
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "lv3:ralt_switch";
  };

  # Make the text console (TTY) follow the xkb layout above.
  console.useXkbConfig = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Optional: lets KDE show Bluetooth devices in the system tray and settings
  services.blueman.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # Shells that tools may look for. Keep bash here deliberately: it is the
  # fallback if nushell ever misbehaves.
  #   sudo chsh -s /run/current-system/sw/bin/bash maikel
  environment.shells = with pkgs; [
    nushell
    bash
  ];

  # Required by the host to evaluate this flake. One of Zed's cargo git
  # dependencies (livekit-rust-sdks) tracks .wav files via Git LFS, and Nix
  # invokes git's LFS smudge while fetching it during evaluation. Nix's git
  # fetcher does not read ~/.gitconfig, so this must be an environment
  # variable -- the .wav files are example assets and are not needed to
  # compile Zed.
  environment.variables.GIT_LFS_SKIP_SMUDGE = "1";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."maikel" = {
    isNormalUser = true;
    description = "Ademuyiwa Afolabi";
    # Nushell as the login shell. Its config is managed by Home Manager in
    # home.nix, so a syntax error is caught at build time rather than
    # locking you out of a login shell.
    shell = pkgs.nushell;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      nixd
      python315FreeThreading
      nil
      nixfmt
    ];
  };

  fonts.packages = with pkgs; [
    lilex
    nerd-fonts.lilex
    geist-font
    nerd-fonts.geist-mono
  ];

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Use Lix instead of CppNix as the Nix implementation.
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

  # Required for flake usage.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.accept-flake-config = true;

  # Restricted settings (substituters, trusted-public-keys) are ignored
  # unless the invoking user is trusted. Without maikel here, the Zed
  # binary cache declared in flake.nix is silently dropped for any non-sudo
  # `nix build`, and Zed gets compiled from source.
  # This option concatenates with its default of [ "root" ], so list only
  # the extra users -- repeating "root" would duplicate it.
  nix.settings.trusted-users = [ "maikel" ];

  # Parallel build limits, sized for 16 cores / 16 GB RAM: up to 4 builds at
  # once, 4 threads each. Do not set these to "auto" -- that equals the core
  # count (16) and will OOM this machine on a heavy build.
  nix.settings.max-jobs = 4;
  nix.settings.cores = 4;

  # Swap as a safety net for heavy builds
  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ]; # 16 GB

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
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

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
