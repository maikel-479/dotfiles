# See docs/system/apps.md (Zen Browser section).
{
  home-manager.users.maikel.programs.zen-browser = {
    enable = true;
    profiles."Default Profile" = {
      path = "63fjfzf6.Default Profile";
      isDefault = true;
      sine.enable = true;
    };
  };
}
