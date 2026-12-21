{ pkgs, ... }:
let
  src = builtins.fetchGit {
    url = "https://github.com/sahaj-b/wayvibes";
    rev = "ff2042eef16c94bda6b14d6f87dc9287ab75bcf3"; # pinned
  };
  wayvibes = pkgs.callPackage "${src}/nix/default.nix" { };
in
{
  environment.systemPackages = [ wayvibes ];

  # Permission to read /dev/input/event*. This lets any process running as
  # maikel read every keystroke, passwords included.
  users.users.maikel.extraGroups = [ "input" ];

  systemd.user.services.wayvibes = {
    description = "Keyboard typing sounds";
    # Only graphical-session.target: cosmic-session.target BindsTo it, and
    # being wanted by cosmic-session.target while also ordered after
    # graphical-session.target makes systemd drop this start job as a cycle.
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" "pipewire.service" ];
    serviceConfig = {
      ExecStart = "${wayvibes}/bin/wayvibes ${src}/soundpacks/cherrymx-brown-pbt -v 3";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
