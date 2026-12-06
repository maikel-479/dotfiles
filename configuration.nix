{
  pkgs,
  inputs,
  ...
}:
let
  locale = "en_US.UTF-8";
in
{
  imports = [
    # ./modules/ai.nix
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

  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  networking = {
    networkmanager.enable = true;
    hostName = "volundr";
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };

  # act runs the local GitHub Actions workflows against this daemon.
  virtualisation.docker.enable = true;

  programs.virt-manager.enable = true;
  programs.tack.enable = true;

  boot.extraModprobeConfig = ''
    options kvm_intel nested=1
  '';

  time.timeZone = "Africa/Lagos";

  i18n = {
    defaultLocale = locale;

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
    cloudflare-warp.enable = true;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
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
    linger = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "libvirtd"
      "kvm"
      "docker"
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
        freetype
        fontconfig
      ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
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

  system.stateVersion = "26.05";
}
