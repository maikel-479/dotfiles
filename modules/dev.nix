{ pkgs, ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  users.users.maikel.packages = [
    pkgs.devenv
    pkgs.jdk21
    pkgs.tlaplus
  ];

  # tests/tla reads the jar from ~/.local/share/tla unless TLA2TOOLS_JAR is set.
  home-manager.users.maikel.home.file.".local/share/tla/tla2tools.jar".source =
    "${pkgs.tlaplus}/share/java/tla2tools.jar";
}
