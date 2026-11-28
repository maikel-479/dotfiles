{
  inputs,
  pkgs,
  ...
}:
{
  home-manager.users.maikel.programs.zen-browser = {
    enable = true;

    profiles."Default Profile" = {
      path = "63fjfzf6.Default Profile";
      isDefault = true;
      sine = {
        enable = true;
        mods = [
          "BetterZenGradientPicker"
          "new-icons"
        ];
      };
    };
  };
}
