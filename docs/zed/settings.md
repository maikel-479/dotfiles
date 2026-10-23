# Zed settings

Source: `config/zed/settings.json` — live-linked to `~/.config/zed/settings.json`
via `modules/zed.nix`. See https://zed.dev/docs/configuring-zed and
`zed: open default settings` for defaults.

## Comment volatility

Comments here are hand-written and do **not** survive a save from Zed's own
settings editor, which rewrites the file from its in-memory model and drops
every comment. Rationale that must survive lives in `modules/zed.nix` and
here, not in `settings.json`. The keymap (`keymap.json`) is immune — Zed
never rewrites it.

## Fonts and metrics

Two faces on purpose:

- `ui_font_family = "Lilex"` — proportional, covers chrome (tabs, project
  panel, menus).
- `buffer_font_family = "Lilex Nerd Font Mono"` — Nerd Font build so editor
  glyphs and file icons resolve. Installed via `modules/stylix.nix`.

Sizes: UI 16, buffer 15. Ref: https://zed.dev/docs/configuring-zed
(`buffer_font_family`, `ui_font_family`).

## Appearance

`theme.mode = "dark"` tracks the OS setting via `"system"` if changed. The
`Hadal Shallows` / `Hadal Midnight` variants are provided by the
`hadal-theme` extension — they only resolve while that extension is
installed.

`icon_theme` is inactive as written: `hadal-theme` declares
`icon_themes = []`, so these names match no icon theme and Zed falls back
to its default. Harmless, but reads as configured when it isn't. Either
point it at a real icon theme (the `flow-icons-private` extension is
installed) or delete the block.

## Editor behaviour

- `vim_mode = true` — required. Every context in `keymap.json` is built
  around `VimControl`, so this must stay on for those bindings to resolve.
  See https://zed.dev/docs/vim and `docs/zed/keymap.md`.
- `vim.use_system_clipboard = "on_yank"` — a vim yank also writes to the
  system clipboard, so yanked text pastes into other apps. Without it, yank
  only fills Zed's internal clipboard.
- `vim.toggle_relative_line_numbers = true` — only meaningful with
  `relative_line_numbers = "enabled"`: flips the gutter to relative in
  insert mode, back to absolute in normal mode.
- `vim.use_smartcase_find = true` — `f`/`t` motions are case-insensitive on
  lowercase input. See vim docs above.
- `show_completions_on_input = true`, `relative_line_numbers = "enabled"`.
- `autosave = "on_focus_change"` — saves when the buffer loses focus. There
  is no timer-based autosave (`after_delay`) — nothing is written while
  typing.
- `tabs` — `close_position: right`, `file_icons: false`,
  `git_status: false`, `activate_on_close: history`,
  `show_close_button: hover`, `show_diagnostics: off`. Ref: all-settings
  `tabs` section.

## Edit predictions

Needs the `github-copilot-cli` binary, installed by `modules/zed.nix`.
Predictions are configured but hidden by default
(`show_edit_predictions = false`); `u p` in `keymap.json` toggles them via
`workspace::ToggleEditPrediction`. Provider `copilot` — alternatives are
`zed` / `none` per all-settings `edit_predictions`.

## Panels

- `project_panel` — `bold_folder_labels: false`,
  `entry_spacing: comfortable`, `file_icons: true`.
- `terminal.toolbar.breadcrumbs = false` — drops the breadcrumb row so the
  terminal is just the shell. `cursor_shape: bar`, `blinking: on`.

## Agent servers

The agent panel talks to Opencode over ACP. `type: custom` means Zed
launches the command itself rather than loading an extension — if Zed is
restarted or the binary moves, this is the entry to re-check:

```json
"Opencode": {
  "command": "/home/maikel/.opencode/bin/opencode2",
  "args": ["acp"],
  "default_config_options": { "model": "opencode/muse-spark-1.3-contributor-free" }
}
```

## Network and sessions

- `proxy = ""` — empty string means "no proxy" in intent, but `""` isn't a
  parseable URI, so Zed may log a warning on load. Safer to delete the key
  and let the default apply unless a proxy is needed.
- `session.trust_all_worktrees = true` — skips the per-worktree trust
  prompt, including worktrees Zed didn't create. Convenient under Nix where
  every activation hands a fresh worktree path; it does mean newly cloned
  repositories are trusted too.
- `cli_default_open_behavior = "existing_window"` — `zed .` reuses a
  running window instead of spawning a second one.
