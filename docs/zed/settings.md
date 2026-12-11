# Zed settings

Source: `config/zed/settings.json` — live-linked to `~/.config/zed/settings.json`
via `home/modules/zed.nix`. See https://zed.dev/docs/configuring-zed and
`zed: open default settings` for defaults.

## Comment-free by design

`settings.json` carries no comments: Zed's settings editor rewrites the
file from its in-memory model and would drop any hand-written comment on
the first save. Rationale lives in `home/modules/zed.nix` and on this page.
`keymap.json` is likewise comment-free, though Zed never rewrites it.

## Fonts and metrics

One face for both roles: `ui_font_family` and `buffer_font_family` are
`Paper Mono`. The buffer enables the font's stylistic sets (`ss01`–`ss04`,
`cv01`) and a slashed zero (`zero`).

Sizes: UI 16, buffer 15. `buffer_font_weight = 400` and
`buffer_line_height = "comfortable"` are the defaults, written out explicitly.
Ref: https://zed.dev/docs/configuring-zed
(`buffer_font_family`, `ui_font_family`).

## Appearance

- `theme.mode = "dark"`; the file also names `Hadal Shallows` as the light
  variant and `Hadal Midnight` as the dark one. Both come from the
  `hadal-theme` extension and only resolve while it is installed.
- `icon_theme` mirrors the same light/dark names. `hadal-theme` declares
  `icon_themes = []`, so these names match no icon theme and Zed falls back
  to its default. Harmless, but reads as configured when it isn't. Either
  point it at a real icon theme (the `flow-icons-private` extension is
  installed) or delete the block.
- `cursor_blink = true`, `cursor_animation.enabled = true` — both are the
  defaults.
- `show_whitespaces = "selection"` — renders whitespace only for selected text.
- `indent_guides.background_coloring = "disabled"`,
  `indent_guides.coloring = "fixed"` — static indent guides without background
  coloring.
- `minimap.show = "never"` — minimap disabled.

## Window and chrome

- `title_bar`: `open_menus_on_hover: false`, `button_layout:
  "platform_default"`, `show_menus: false`, `show_branch_status_icon:
  false`. There is no `show` key, so Zed's default title-bar visibility
  applies; these keys only matter while the title bar is shown.
- `window_title_format = "${projectName}${fileName}"`,
  `window_title_separator = " — "` — controls the OS/window-manager title.
- `tab_bar`: `show: true` (visible), `show_pinned_tabs_in_separate_row:
  false`.
- `tabs` — `close_position: right`, `file_icons: false`, `git_status: false`,
  `activate_on_close: history`, `show_close_button: hover`,
  `show_diagnostics: all`. Ref: all-settings `tabs`.

## Editor behavior

- `autosave = "on_focus_change"` — saves when the buffer loses focus. There is
  no timer-based autosave (`after_delay`) — nothing is written while typing.
- `format_on_save = "modifications"` — on save, only lines with unstaged
  changes get formatted, not the whole buffer. Ref: all-settings
  `format_on_save`.
- `tab_size = 2` — down from the default 4.
- `show_completions_on_input = true`.
- `relative_line_numbers = "enabled"`.
- `diff_view_style = "unified"`.
- `semantic_tokens = "combined"` — merges LSP semantic tokens with syntax
  highlighting.

## Vim

- `vim_mode = true` — required. Every context in `keymap.json` is built around
  `VimControl`, so this must stay on for those bindings to resolve. See
  https://zed.dev/docs/vim and `docs/zed/keymap.md`.
- `vim.use_system_clipboard = "on_yank"` — a vim yank also writes to the
  system clipboard, so yanked text pastes into other apps. Without it, yank
  only fills Zed's internal clipboard.
- `vim.toggle_relative_line_numbers = true` — with
  `relative_line_numbers = "enabled"`, this flips the gutter to relative in
  insert mode and back to absolute in normal mode.
- `vim.use_smartcase_find = true` — `f`/`t` motions are case-insensitive on
  lowercase input. See vim docs above.

## Edit predictions

- `show_edit_predictions = false` — predictions are hidden globally by
  default; `u p` in `keymap.json` toggles them via
  `workspace::ToggleEditPrediction`.
- `edit_predictions.mode = "subtle"`, `provider = "mercury"` — uses Inception
  Labs' Mercury Coder. Enter an API key from their dashboard once, in Settings
  Editor → Edit Predictions → Configure Providers. `open_ai_compatible_api.api_url`
  is present but empty. Alternatives include `zed` (Zed's built-in Zeta),
  `copilot`, `codestral`, and `none` per all-settings `edit_predictions`.
- `languages."C++".show_edit_predictions = false` — explicit for C++ buffers;
  they stay off even if the global default is turned on.

## Panels

- `project_panel` — `sticky_scroll: true`, `button: true`,
  `bold_folder_labels: false`, `entry_spacing: comfortable`,
  `file_icons: true`.
- `outline_panel.dock = "left"` — docks the outline panel on the left.
  `multi_buffer_hide_symbols` is not set, so its default applies; it only
  matters while an outline panel is bound to a multibuffer.

## Terminal

- `font_family = "GeistMono Nerd Font Mono"` — a different face from the buffer
  on purpose; the Nerd Font build is installed by `home/modules/stylix.nix`
  (`nerd-fonts.geist-mono` in `home.packages`), so terminal glyphs resolve too.
- `toolbar.breadcrumbs = false` — drops the breadcrumb row so the terminal is
  just the shell.
- `cursor_shape = "bar"`, `blinking = "on"`.
- `env.TERM = ""` reads as a TERM override but is inert as written: Zed walks
  `terminal.env` into the child environment and then hard-codes its own
  defaults on top (`ZED_TERM`, `TERM_PROGRAM`, `TERM=xterm-256color`,
  `COLORTERM`), so the shell still sees `xterm-256color` — check with
  `echo $TERM` before relying on it.
- `detect_venv` activates a Python virtual environment (with the default
  activate script) when a terminal starts in a directory containing one of
  `.env`, `env`, `.venv`, `venv` — the default directory list.

## Languages and LSP

- `languages."C++".show_edit_predictions = false` — see Edit predictions.
- `lsp.rust-analyzer.binary.path` pins rust-analyzer to the
  `1.98.1-x86_64-unknown-linux-gnu` rustup toolchain. `initialization_options.linkedProjects`
  points at `/home/maikel/Projects/zed-projects/anchors/Cargo.toml`.
- `lsp.canc.binary.path` points at `/home/maikel/.cargo/bin/canc`.
- `lsp.nil.settings.nil.nix.flake.autoArchive = true` — lets Nil auto-archive
  flake inputs when needed.
- `global_lsp_settings.semantic_token_rules` customizes semantic token styling
  for keyword/comment annotations (e.g. `todo`, `fixme`, `bug`, `hack`,
  `perf`, `note`, `Challenge`, and comment emphasis/code modifiers). These are
  visual rules layered on top of `semantic_tokens = "combined"`.

## Agent servers

The agent panel talks to ACP servers. `type: registry` entries come from the
ACP registry, which Zed launches itself. `type: custom` means Zed launches
the command directly rather than loading an extension — if Zed is restarted
or the binary moves, these are the entries to re-check:

```json
"agent_servers": {
  "pi-acp": { "type": "registry" },
  "mistral-vibe": { "type": "registry" },
  "Opencode": {
    "type": "custom",
    "command": "/home/maikel/.opencode/bin/opencode2",
    "args": ["acp"],
    "default_config_options": { "model": "opencode/hy4-flash-free" }
  },
  "fx": {
    "type": "custom",
    "command": "fx",
    "args": ["acp"],
    "default_config_options": { "model": "subq-savant-latest" }
  }
}
```

The `Opencode` and `fx` entries pin the default model handed to every new
thread as an ACP config option. Both halves of the `<provider>/<model>` id
have to match the id the server reports, so update the string, restart Zed,
and confirm the panel's model picker names it.

## Environment and session

- `cli_default_open_behavior = "existing_window"` — `zed .` reuses a running
  window instead of spawning a second one.
- `load_direnv = "shell_hook"` — Zed picks up a project's direnv environment
  for language servers and tasks through the shell hook, so direnv loads when
  the shell enters the directory, exactly like a normal terminal; `direct`
  would run `direnv export json` itself and skip the hook. `direnv` comes from
  `home/modules/dev.nix` (with `nix-direnv`); each project still needs a
  one-time `direnv allow`. Ref: all-settings `load_direnv`, and see
  [system/dev.md](../system/dev.md).
- `proxy = ""` — empty string means "no proxy" in intent, but `""` isn't a
  parseable URI, so Zed may log a warning on load. Safer to delete the key and
  let the default apply unless a proxy is needed.
- `session.trust_all_worktrees = true` — skips the per-worktree trust prompt,
  including worktrees Zed didn't create. Convenient under Nix where every
  activation hands a fresh worktree path; it does mean newly cloned
  repositories are trusted too.
- `telemetry.anthropic_retention = false`, `diagnostics = true`,
  `metrics = false` — keeps diagnostic telemetry enabled while disabling
  Anthropic retention and metrics.
