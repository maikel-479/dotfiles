# See docs/system/apps.md (Zen Browser section).
{
  inputs,
  pkgs,
  ...
}:
{
  # Note: `policies` is a callPackage argument of the package, not an
  # overridable attribute, so it cannot be set from here. Use
  # home-manager...programs.zen-browser.policies for that.
  #
  # Sine's bootloader is left enabled (commit d86993c proved it opens a
  # window with an empty mod list). Zen once hung here with no window
  # mapped; a mod, not the loader, is what triggers it. The mod list is
  # therefore added one entry at a time, with a commit after each, so a
  # bad mod can be identified and removed from this list.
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
