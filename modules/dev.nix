{ pkgs, ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  users.users.maikel.packages = [ pkgs.devenv ];
}
