# See docs/system/desktop.md (Plasma section).
{ ... }:
{
  services = {
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
    xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
        options = "lv3:ralt_switch";
      };
    };
  };
}
