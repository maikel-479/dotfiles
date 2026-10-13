{ ... }:
{
  home-manager.users.maikel.home.file = {
    ".bashrc".source = ../../config/global/bashrc.sh;
  };
}
