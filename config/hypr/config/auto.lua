
hl.on("hyprland.start", function ()
  hl.exec_cmd(
    "systemctl --user import-environment XDG_CURRENT_DESKTOP XDG_SESSION_TYPE "
      .. "WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DISPLAY"
  )
  hl.exec_cmd("systemctl --user start nixos-fake-graphical-session.target")
end)
