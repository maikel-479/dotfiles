{ ... }:
{
  home-manager.users.maikel.xdg.configFile = {
    "nushell/config.nu".source = ../../config/nushell/config.nu;
    "nushell/env.nu".source = ../../config/nushell/env.nu;
  };
}
