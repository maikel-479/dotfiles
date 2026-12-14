# Zed settings

Source: `config/zed/settings.json` — live-linked to `~/.config/zed/settings.json`
via `home/modules/zed.nix`. See https://zed.dev/docs/configuring-zed and
`zed: open default settings` for defaults.

## Comment volatility

Comments here are hand-written and do **not** survive a save from Zed's own
settings editor, which rewrites the file from its in-memory model and drops
every comment. Rationale that must survive lives in `home/modules/zed.nix` and
here, not in `settings.json`. The keymap (`keymap.json`) is immune — Zed
never rewrites it.

## Fonts and metrics

Two faces on purpose:

- `ui_font_family = "Lilex"` — proportional, covers chrome (tabs, project
  panel, menus).
- `buffer_font_family = "Lilex Nerd Font Mono"` — Nerd Font build so editor
  glyphs and file icons resolve. Installed via `modules/stylix.nix`.

Sizes: UI 16, buffer 15. `buffer_font_weight = 400` and
`buffer_line_height = "comfortable"` are the defaults, written out explicitly.
Ref: https://zed.dev/docs/configuring-zed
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
- `tab_size = 2` — down from the default 4.
- `format_on_save = "modifications"` — on save only lines with unstaged
  changes get formatted, not the whole buffer. Ref: all-settings
  `format_on_save`.
- `cursor_blink = true`, `cursor_animation.enabled = true` — both are the
  defaults.
- `autosave = "on_focus_change"` — saves when the buffer loses focus. There
  is no timer-based autosave (`after_delay`) — nothing is written while
  typing.
- `tabs` — `close_position: right`, `file_icons: false`,
  `git_status: false`, `activate_on_close: history`,
  `show_close_button: hover`, `show_diagnostics: off`. Ref: all-settings
  `tabs` section.

## Edit predictions

Provider `mercury` — Inception Labs' Mercury Coder; enters an API key from
their dashboard once, in Settings Editor → Edit Predictions → Configure
Providers. Predictions are configured but hidden by default
(`show_edit_predictions = false`); `u p` in `keymap.json` toggles them via
`workspace::ToggleEditPrediction`. Alternatives include `zed` (Zed's built-in
Zeta), `copilot`, `codestral`, and `none` per all-settings `edit_predictions`.

`languages."C++".show_edit_predictions = true` re-enables automatic
predictions for C++ buffers only; every other language keeps the hidden
default.

## Panels

- `project_panel` — `bold_folder_labels: false`,
  `entry_spacing: comfortable`, `file_icons: true`.
- `outline_panel.multi_buffer_hide_symbols = false` — the default, written
  out explicit; only matters while an outline panel is bound to a
  multibuffer.
- `terminal` — `font_family: "GeistMono Nerd Font Mono"` — a different face
  from the buffer on purpose; the Nerd Font build comes from the stylix
  monospace slot (`modules/stylix.nix`), so terminal glyphs resolve too.
  `env.TERM = ""` reads as a TERM override but is inert as written: Zed walks
  `terminal.env` into the child environment and then hard-codes its own
  defaults on top (`ZED_TERM`, `TERM_PROGRAM`, `TERM=xterm-256color`,
  `COLORTERM`), so the shell still sees `xterm-256color` — check with
  `echo $TERM` before relying on it. `detect_venv` activates a Python virtual
  environment (with the default activate script) when a terminal starts in a
  directory containing one of `.env`, `env`, `.venv`, `venv` — the default
  directory list. `toolbar.breadcrumbs = false` drops the breadcrumb row so
  the terminal is just the shell. `cursor_shape: bar`, `blinking: on`.

## Agent servers

The agent panel talks to Opencode over ACP. `type: custom` means Zed
launches the command itself rather than loading an extension — if Zed is
restarted or the binary moves, this is the entry to re-check:

```json
"agent_servers": {
  "mistral-vibe": { "type": "registry" },
  "Opencode": {
    "type": "custom",
    "command": "/home/maikel/.opencode/bin/opencode2",
    "args": ["acp"],
    "default_config_options": { "model": "opencode/glm-5.3-flash-free" }
  }
}
```

`mistral-vibe` is installed from the ACP registry — Zed owns launching it,
there is nothing to re-check on its behalf. The `Opencode` entry pins the
model handed to every new thread as a default ACP config option; both halves
of the `<provider>/<model>` id have to match the id Opencode reports, so
update the string, restart Zed, and confirm the panel's model picker names it.

Settings under `agent`:

- `default_model` — `provider: opencode`, `model:
  zen/muse-spark-1.2`, `enable_thinking: true`, `effort: "xhigh"`: the model
  and reasoning the panel opens with, as saved from the model picker.
  `favorite_models` and `model_parameters` are empty placeholders.
- `sandbox_permissions.allow_unsandboxed = true` — pre-approves running
  Zed-Agent terminal commands without the OS sandbox (and leaves `fetch`
  unrestricted), so no approval prompts appear. This is the broadest grant;
  it only covers the Zed Agent, not the Opencode external agent. Ref:
  https://zed.dev/docs/ai/sandboxing.md.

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
- `load_direnv = "shell_hook"` — Zed picks up a project's direnv environment
  for language servers and tasks through the shell hook, so direnv loads when
  the shell enters the directory, exactly like a normal terminal; `direct`
  would run `direnv export json` itself and skip the hook. `direnv` comes
  from `modules/dev.nix` (with `nix-direnv`); each project still needs a
  one-time `direnv allow`. Ref: all-settings `load_direnv`, and see
  [system/dev.md](../system/dev.md).
