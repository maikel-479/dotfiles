# Zen browser, through the zen-browser flake's Home Manager module.
#
# This adopts the existing "Default Profile" by name and id, so the
# declarative settings land in the daily profile instead of a new one.
# Mod IDs come from https://github.com/sineorg/store/tree/main/mods
{
  home-manager.users.maikel.programs.zen-browser = {
    enable = true;
    profiles."Default Profile" = {
      # Directory name as-is, so this adopts the daily profile
      # instead of creating a new one.
      path = "63fjfzf6.Default Profile";
      isDefault = true;
      sine.enable = true;
    };
  };
}
