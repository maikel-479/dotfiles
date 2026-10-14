--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Per-workspace master orientations.
-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ ("Workspace Rules")
-- The idea: match the master placement to the task. Wide master on top suits
-- code (editor above, terminals in a row below); centered master suits focused
-- writing/review. Retarget the workspace numbers to your own layout.
hl.workspace_rule({
    workspace   = "2",
    layout_opts = { orientation = "top" },
})
-- hl.workspace_rule({
--     workspace   = "3",
--     layout_opts = { orientation = "center" },
-- })

-- Screen tearing (opt-in per game).
-- See https://wiki.hypr.land/configuring/extra/tearing/
-- Requires the master toggle general.allow_tearing = true (currently false
-- in look.lua). Tearing only applies when the game is fullscreen and the only
-- visible thing on that monitor. If a tearing game freezes instead of
-- tearing, the GPU driver lacks support -- don't file it as a Hyprland bug.
-- hl.window_rule({
--     name  = "tear-cs2",
--     match = { class = "cs2" },
--
--     immediate = true,
-- })
