{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  services = {
    desktopManager.plasma6.enable = true;
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
        options = "lv3:ralt_switch";
      };
    };
  };

  qt.enable = true;
  qt.platformTheme = "kde";

  qt.style = lib.mkForce null;
  home-manager.users.maikel.qt.style = lib.mkForce { name = null; };

  environment.systemPackages = [
    inputs.darkly.packages.${pkgs.stdenv.hostPlatform.system}.darkly-qt6
  ];
}
