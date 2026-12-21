# NixOS module for battery-charge-limit.
#
# Add this to configuration.nix:
#   imports = [ /path/to/battery-charge-limit/nixos-module.nix ];
#
# Then run: sudo nixos-rebuild switch
#
# Keep this file next to the battery-charge-limit script: the path below is
# resolved relative to this module.
{ pkgs, ... }:
let
  chargeLimit = pkgs.writeShellScriptBin "battery-charge-limit" ''
    exec ${pkgs.bash}/bin/bash ${./battery-charge-limit} "$@"
  '';
in
{
  environment.systemPackages = [ chargeLimit ];

  systemd.services.battery-charge-limit = {
    description = "Apply Dell battery charge thresholds (stop at 100%, resume at 95%)";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    unitConfig.ConditionPathExists = "/sys/class/firmware-attributes/dell-wmi-sysman/attributes/PrimaryBattChargeCfg";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${chargeLimit}/bin/battery-charge-limit apply 95 100";
      RemainAfterExit = true;
    };
  };
}
