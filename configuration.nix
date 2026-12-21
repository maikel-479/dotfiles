{
  pkgs,
  inputs,
  ...
}:
let
  locale = "en_US.UTF-8";
in
{
  imports = (import ./imports.nix) ++ [
    ./modules/battery-charge-limit/nixos-module.nix
  ];
  boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      devices = [ "nodev" ];
      configurationLimit = 5;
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
  programs.ssh.startAgent = true;

  documentation.dev.enable = true;
  documentation.man.enable = true;

  # tack 2.0.0 ships a Nushell vendor-autoload script using the legacy
  # `{|spans|}` external completer, which Nushell 0.117 deprecates. Vendor
  # autoloads run AFTER config.nu, so this can't be fixed from user config.
  # Patch the package's autoload file to the modern `[place, buffer]` API
  # (behavior preserved, delegation kept for any previously-registered
  # completer, e.g. nu_plugin_compl).
  programs.tack.package = pkgs.tack.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      cat > $out/share/nushell/vendor/autoload/tack.nu <<'NU'
      $env.config.completions.external.enable = true
      $env.config.completions.external.completer = do {
          let previous = $env.config.completions.external.completer?
          {|place, buffer|
              let spans = $place.command
              if ($spans | first) == "tack" {
                  COMPLETE=nu ^tack -- ...($spans | skip 1) | from json
              } else if $previous != null {
                  try { do $previous $spans } catch { do $previous $place $buffer }
              }
          }
      }
      NU
    '';
  });

  boot.extraModprobeConfig = ''
    options kvm_intel nested=1
  '';

  fileSystems."/run/media/maikel/Carrier" = {
    device = "/dev/disk/by-uuid/F41675131674D856";
    fsType = "ntfs3";
    options = [ "uid=1000" "gid=100" "umask=022" "nofail" ];
  };
  fileSystems."/tmp" = {
    device = "tmpfs";
    fsType = "tmpfs";
    options = [ "mode=1777" "size=4G" ];
  };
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
    oo7.enable = true;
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
    # cache.nixos.org is unreachable from this network; the USTC mirror
    # serves the same official-signed store paths. mkForce overrides the
    # default list, which still contains cache.nixos.org.
    substituters = pkgs.lib.mkForce [
      "https://cache.manic.systems"
      "https://nyx-cache.chaotic.cx/"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
    ];
    # If a substituter is unreachable, build locally instead of failing.
    fallback = true;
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

  # Swap only under real memory pressure. The kernel default is 60; a
  # runtime tweak had raised it to 100, paging out RAM while it sat free.
  boot.kernel.sysctl."vm.swappiness" = 10;

  # 238G ext4 partition: /home lives here, freeing ~119G on root.
  # nofail keeps the old /home on root usable if the mount ever fails.
  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/1c6cba23-ffb3-4f7e-bd45-4f221dea992f";
    fsType = "ext4";
    options = [
      "noatime"
      "nofail"
    ];
  };

  system.stateVersion = "26.05";
}
