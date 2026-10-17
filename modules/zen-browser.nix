# See docs/system/apps.md (Zen Browser section).
{
  inputs,
  pkgs,
  ...
}:
{
  # Sine's bootloader ships inside the base package as lib/zen-bin-*/config.js
  # (and defaults/pref/config-pref.js). It runs at every launch, before any
  # window maps: Zen starts, draws no window, and never exits. It ignores
  # --safe-mode and fresh profiles, because it is not in the profile.
  #
  # This override replaces those two files with an empty script instead of
  # letting the Home Manager module's Sine postInstall write the real loader
  # over them. The Sine engine and mod files under chrome/ stay untouched,
  # so mods still apply; only the in-browser Sine settings UI is lost.
  #
  # Note: `policies` is a callPackage argument of the package, not an
  # overridable attribute, so it cannot be set from here. Use
  # home-manager...programs.zen-browser.policies for that.
  home-manager.users.maikel.programs.zen-browser.package =
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta.overrideAttrs
      (old: {
        postInstall = (old.postInstall or "") + ''
          for libdir in "$out"/lib/zen-bin-*; do
            chmod -R u+w "$libdir/defaults"
            echo "// Sine bootloader disabled (NixOS module)" > "$libdir/config.js"
            echo "// Sine bootloader disabled (NixOS module)" \
              > "$libdir/defaults/pref/config-pref.js"
          done
        '';
      });

  home-manager.users.maikel.programs.zen-browser = {
    enable = true;

    profiles."Default Profile" = {
      path = "63fjfzf6.Default Profile";
      isDefault = true;
      sine.enable = true;
    };
  };
}
