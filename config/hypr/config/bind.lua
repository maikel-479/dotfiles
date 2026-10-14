---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local browser     = "zen-beta"
local editor      = "zeditor"
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"
local lock        = "hyprlock"

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Launchers. See https://wiki.hypr.land/Configuring/Core/Binds/ for more.
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + N",      hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + space",  hl.dsp.exec_cmd(menu))

-- Windows: close (graceful), kill (SIGKILL), exit Hyprland
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mainMod .. " + M",         hl.dsp.exit())

-- Windows: float, fullscreen, maximize, pseudo-tile, center
hl.bind(mainMod .. " + V",       hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",       hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + P",       hl.dsp.window.pseudo())
hl.bind(mainMod .. " + C",       hl.dsp.window.center())

-- Move focus with arrows or vim keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }))

-- Move the active window with SHIFT + arrows/vim keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down" }))

-- Master layout. See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/
-- The core loop: G promotes a window to master (xmonad-style, focus follows
-- into master), SHIFT+G flip-flops between master and whatever you were doing.
hl.bind(mainMod .. " + Tab",         hl.dsp.layout("cyclenext")) -- focus next window in layout
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.layout("cycleprev")) -- focus previous window in layout
hl.bind(mainMod .. " + G",           hl.dsp.layout("swapwithmaster master"))  -- promote to master, take focus
hl.bind(mainMod .. " + SHIFT + G",   hl.dsp.layout("focusmaster previous"))   -- master <-> last window toggle
hl.bind(mainMod .. " + I",           hl.dsp.layout("addmaster"))          -- one more master window
hl.bind(mainMod .. " + SHIFT + I",   hl.dsp.layout("removemaster"))       -- one fewer master window
hl.bind(mainMod .. " + O",           hl.dsp.layout("orientationnext"))    -- rotate master area placement
hl.bind(mainMod .. " + SHIFT + O",   hl.dsp.layout("orientationcenter"))  -- jump to centered focus layout
-- Roll: rotate the stack underneath you while focus stays on master.
-- Read docs in master while typing in master.
hl.bind(mainMod .. " + CTRL + J",    hl.dsp.layout("rollnext"))
hl.bind(mainMod .. " + CTRL + K",    hl.dsp.layout("rollprev"))
-- Split presets: exact master ratios. Nudge with CTRL+H/L for the in-between.
hl.bind(mainMod .. " + CTRL + H",    hl.dsp.layout("mfact -0.05"))         -- shrink master area
hl.bind(mainMod .. " + CTRL + L",    hl.dsp.layout("mfact +0.05"))         -- grow master area
hl.bind(mainMod .. " + CTRL + 1",    hl.dsp.layout("mfact exact 0.50"))    -- pair mode: even split
hl.bind(mainMod .. " + CTRL + 2",    hl.dsp.layout("mfact exact 0.65"))    -- focus mode: master dominates
hl.bind(mainMod .. " + CTRL + 3",    hl.dsp.layout("mfact exact 0.80"))    -- present mode: stack is a sidebar

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Session: reload config, lock screen (hyprlock needs no args)
-- Note: hl.dsp.reload_config() only exists on latest git; v0.56.2 needs hyprctl.
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + ALT + L",   hl.dsp.exec_cmd(lock))

-- Screenshots via grim + slurp, saved to ~/Pictures/Screenshots
hl.bind("Print",             hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%F_%T).png"))
hl.bind("SHIFT + Print",     hl.dsp.exec_cmd("mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +%F_%T).png"))

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
