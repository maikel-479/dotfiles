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
    # cosmic-session.target is added because COSMIC may not activate
    # graphical-session.target; a missing unit is simply ignored elsewhere.
    wantedBy = [ "graphical-session.target" "cosmic-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" "pipewire.service" ];
    serviceConfig = {
      ExecStart = "${wayvibes}/bin/wayvibes ${src}/soundpacks/cherrymx-brown-pbt -v 3";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
