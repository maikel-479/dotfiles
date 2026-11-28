# See docs/system/configuration.md.
{
  # config,
  # lib,
  pkgs,
  inputs,
  ...
}:
let
  locale = "en_US.UTF-8";
in
{
  imports = [
    ./hardware-configuration.nix
    ./modules/desktop/nvidia.nix
    ./modules/stylix.nix
    ./modules/desktop/plasma.nix
    ./modules/desktop/hyprland.nix
    ./modules/desktop/noctalia.nix
    ./modules/zed.nix
    ./modules/zen-browser.nix
    ./modules/dev.nix
    ./pkgs.nix
  ];

  boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      devices = [ "nodev" ];
      configurationLimit = 10;
      useOSProber = true;
    };
    efi.canTouchEfiVariables = true;
  };

  networking = {
    networkmanager.enable = true;
    hostName = "volundr";
    # proxy.default = "http://user:password@proxy:port/";
    # proxy.noProxy = "127.0.0.1,localhost,internal.domain";
    # firewall.allowedTCPPorts = [ ... ];
    # firewall.allowedUDPPorts = [ ... ];
    # firewall.enable = false;
  };

  # Enable KVM / Libvirtd daemon
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true; # Emulates TPM 2.0 (Required if you want to run a Windows 11 VM)
      # ovmf.enable = true;  # Enables UEFI bios boot mode for VMs
    };
  };

  # Installs the graphical user interface for managing your VMs
  programs.virt-manager.enable = true;
  programs.tack.enable = true;

  # Force Intel Nested Virtualization so you can run Docker/minikube inside your VMs
  boot.extraModprobeConfig = ''
    options kvm_intel nested=1
  '';

  time.timeZone = "Africa/Lagos";

  i18n = {
    defaultLocale = locale;

    # en_US.UTF-8 everywhere, no en_NG. Two reasons:
    # 1. Plasma wrote `LANG=en_NG` into `~/.config/plasma-localerc`, and
    #    that per-user override beats `/etc/locale.conf` for every session.
    # 2. The `en_NG/UTF-8` entry in the glibc locale archive does not load:
    #    `setlocale(LC_ALL, "en_NG")` fails with ENOENT even though the name
    #    is in the archive, so every session warned with
    #    "cannot change locale (en_NG): No such file or directory".
    # The Plasma override is reset to en_US.UTF-8 in `plasma-localerc`.
    extraLocales = [
      "${locale}/UTF-8"
      "C.UTF-8/UTF-8"
    ];

    extraLocaleSettings = {
      LC_ADDRESS = locale;
      LC_IDENTIFICATION = locale;
      LC_MEASUREMENT = locale;
      LC_MONETARY = locale;
      LC_NAME = locale;
      LC_NUMERIC = locale;
      LC_PAPER = locale;
      LC_TELEPHONE = locale;
      LC_TIME = locale;
    };
  };

  services = {
    xserver.enable = true;
    printing.enable = true;
    blueman.enable = true;
    pulseaudio.enable = false;
    libinput.enable = true;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      # jack.enable = true;
    };
  };

  security.rtkit.enable = true;
  console.useXkbConfig = true;

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  environment.shells = with pkgs; [
    bash
    nushell
  ];

  environment.variables.GIT_LFS_SKIP_SMUDGE = "1";

  users.users."maikel" = {
    isNormalUser = true;
    description = "Ademuyiwa Afolabi";
    shell = pkgs.bash;
    linger = true; # NOTE: Enables user sessions to persist after logout(Required for Superlogical-Rex).
    extraGroups = [
      "networkmanager"
      "wheel"
      # brightnessctl's udev rule chgrp's /sys/class/backlight/*/brightness
      # to `video`; without this the XF86MonBrightness* binds fail with
      # "Permission denied".
      "video"
      "libvirtd"
      "kvm"
    ];
  };

  programs = {
    firefox.enable = true;
    nushell.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        alsa-lib
        stdenv.cc.cc.lib
        wayland
        libxkbcommon
        libGL
        vulkan-loader
      ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    # Exposes pkgs.helium; consumed by pkgs.nix. `helium` is not in
    # nixpkgs, so without this the systemPackages list fails to evaluate.
    inputs.helium-flake.overlays.default
    (final: prev: {
      inherit (prev.lixPackageSets.stable)
        nixpkgs-review
        nix-eval-jobs
        nix-fast-build
        colmena
        ;
    })
  ];

  nix.settings = {
    extra-substituters = [ "https://cache.manic.systems" ];
    extra-trusted-public-keys = [
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
    ];
  };

  nix = {
    package = pkgs.lix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      accept-flake-config = true;
      trusted-users = [ "maikel" ];
      max-jobs = 4;
      cores = 4;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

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

  # services.openssh.enable = true;

  # system.copySystemConfiguration = true;

  system.stateVersion = "26.05";
}
