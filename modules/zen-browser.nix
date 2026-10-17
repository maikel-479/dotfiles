# See docs/system/apps.md (Zen Browser section).
{
  inputs,
  pkgs,
  ...
}:
{
  # Step 1: bootloader restored by the module, no package override.
  # The previous commit (9aa3da6) disabled it with a postInstall override
  # because Zen never mapped a window. With the mod list emptied, this
  # rebuild tests whether the bootloader alone is safe.
  #
  # Note: `policies` is a callPackage argument of the package, not an
  # overridable attribute, so it cannot be set from here. Use
  # home-manager...programs.zen-browser.policies for that.
  home-manager.users.maikel.programs.zen-browser = {
    enable = true;

    profiles."Default Profile" = {
      path = "63fjfzf6.Default Profile";
      isDefault = true;
      sine = {
        enable = true;
        # Added one at a time, one commit each. Empty now.
        mods = [ ];
      };
    };
  };
}
