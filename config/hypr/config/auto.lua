-- See docs/hypr/input.md (autostart).
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-- Hyprland can run outside a display-manager session, in which case
-- graphical-session.target is never activated. xdg-desktop-portal.service
-- has Requisite=graphical-session.target, so it fails with 'dependency'
-- and apps (Zed, etc.) get "Could not activate remote peer
-- org.freedesktop.portal.Desktop". The real target carries
-- RefuseManualStart=yes and cannot be started by name, so use the NixOS
-- target that BindsTo it. See docs/troubleshooting.md.
hl.on("hyprland.start", function ()
  -- Let systemd --user see the session, so the portal picks the Hyprland
  -- backend instead of falling back to GTK.
  hl.exec_cmd(
    "systemctl --user import-environment XDG_CURRENT_DESKTOP XDG_SESSION_TYPE "
      .. "WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DISPLAY"
  )
  hl.exec_cmd("systemctl --user start nixos-fake-graphical-session.target")
end)
