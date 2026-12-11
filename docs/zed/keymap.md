# Zed keymap

Source: `config/zed/keymap.json` — live-linked to `~/.config/zed/keymap.json`
via `home/modules/zed.nix`. Zed never rewrites this file; like the rest of the
config it is comment-free, and the rationale lives here.

Refs: https://zed.dev/docs/key-bindings, https://zed.dev/docs/vim.

## Precedence and debugging

User keybindings have highest precedence; loaded after all base keymaps
(`default-linux`, `vim`) and `override.json`. Bindings are grouped by area
so they are easy to find and disable.

Contexts match one level at a time, so vim contexts must be combined with
`Editor` or used on their own. `VimControl` = `vim_mode == normal ||
vim_mode == visual || vim_mode == operator` (see vim docs).

Debugging: `dev: open key context view` shows the active context stack;
the pending-keystrokes indicator lists which bindings a pending chord can
still match (`alt-/` = `which_key::ShowPendingBindings`).

## Vim escape (`jk` / `kj`)

Context `vim_mode == insert || vim_mode == replace` → `vim::NormalBefore`.
Leaves insert mode without reaching for escape. Only works in
insert/replace: in normal mode `j`/`k` are `vim::Down`/`Up`, so the Vim
layer consumes the first key and the chord never completes. Cost: typing a
literal `jk` now waits out the 1s chord timeout.

## Help / hover (`g h`)

Context `VimControl && !menu` → `editor::Hover`. Pinned to whatever
`shift-k` does in the base keymap. In real Vim `shift-k` is `:help`; Zed
has no `:help` action, so LSP hover is the equivalent (renders nothing
without a language server). Pinned here so it survives base-keymap updates.

## Move lines (`shift-k` / `shift-j`)

Context `VimControl && !menu` → `editor::MoveLineUp/Down` on the current
line or visual selection. Replaces `shift-j = vim::JoinLines` (vim `J`)
and `shift-k = editor::Hover` (vim `K`; hover kept on `g h`). Same actions
also on `alt-up/down` and `[ e` / `] e`.

## Leader `,` (global, context-free)

No `context` key → active everywhere: panes, docks, terminal, every vim
mode. Keep short and pane-agnostic. Currently only `, z =
workspace::ToggleZoom` (maximize/restore focused pane).

Caveat: `,` is unbound in insert mode so nothing blocks the chord — but a
comma that could start a chord waits the 1s timeout, and `, z` zooms
instead of typing. Commas are everywhere in code, so prefer `shift-escape`
(the base binding) while typing, or scope this block to
`Dock || (Editor && vim_mode != insert)`.

## Leader `,` (editors, `VimControl && !menu`)

Scoped to normal/visual/operator so `,` types normally in insert mode. Add
chords as `", x": ...`. Trade-off: bare `,` is `vim::RepeatFindReversed`
in the base keymap; Zed waits the 1s chord timeout before falling back.

| Chord | Action | Base equivalent |
|---|---|---|
| `alt-;` | `command_palette::Toggle` | kept off `alt-,` (`editor::GoToPreviousHunk`) |
| `, =` | `editor::Format` | format-on-save also runs (`modifications`) |
| `, f` | `file_finder::Toggle` | `ctrl-p` |
| `, d` | `diagnostics::Deploy` | `ctrl-shift-m` |
| `, /` | `pane::DeploySearch` | project search |
| `, e` | `project_panel::ToggleFocus` | file explorer |
| `, a` | `agent::ToggleFocus` | `ctrl-?` |
| `, r` | `projects::OpenRecent` | `ctrl-alt-o` |
| `, t` | `terminal_panel::Toggle` | `` ctrl-` `` |
| `, l` | `lsp_tool::ToggleMenu` | `ctrl-alt-l` |
| `, L` | `language_selector::Toggle` | — |
| `, o` | `outline_panel::Toggle` | — |
| `, g` | `git_panel::ToggleFocus` | `ctrl-shift-g` |
| `, g b/w/c/a/f/p/l/s/u/d/m/h/r/t/n/i` | `git::Branch/Worktree/Commit/Amend/Fetch/Push/Pull/StageAll/UnstageAll/OpenFileDiff/OpenModifiedFiles/Blame/Restore/ViewStash/CreatePullRequest/Init` | see base git bindings |
| `, \` | `pane::SplitRight` | `ctrl-\` |
| `, -` | `pane::SplitDown` | `ctrl-k down` |
| `, ]` / `, [` | `workspace::ToggleRightDock/LeftDock` | `ctrl-alt-b` / `ctrl-b` |

## Prefix `u` (appearance and predictions)

Context `VimControl && !menu`. Second special key next to `,`. `u` is
`vim::Undo`, so chords sit on top of it: press `u` and stop and Zed waits
the 1s timeout before undo fires.

- `u t` `theme::ToggleMode` (light↔dark)
- `u h` `theme_selector::Toggle`
- `u i` `icon_theme_selector::Toggle`
- `u p` `workspace::ToggleEditPrediction` — note: `workspace::`, there is
  no `editor::` action by that name, so an `editor::` binding would
  silently never resolve.

## Terminal

- `Workspace && !Terminal`: `alt-t = workspace::NewCenterTerminal`. Opens a
  new centre terminal. Replaces `task::Rerun` at Workspace level; `!Terminal`
  keeps the Terminal-context `terminal::RerunTask` alive inside the panel.
- `Dock`: `, t = terminal_panel::Toggle`. The editor-scoped leader can't
  reach docks since `VimControl` only exists on Editor nodes. Dock covers
  terminal/project/agent panels. Deliberately not context-free: that would
  fire in insert mode and eat sequences like `f(a, t)`.

## Project panel (netrw-style)

Context `ProjectPanel && not_editing` so letters still type into the filter
field or rename box. Replaces from base vim keymap: `d NewDirectory →
Delete`, `o OpenSplitHorizontal → RevealInFileManager`, `x
RevealInFileManager → Cut`. `NewDirectory` survives on `n d`; horizontal
split moved to `shift-o` (was free); `%` still creates a file.

`d Delete`, `r Rename`, `a NewFile`, `n NewDirectory`, `x Cut`, `y Paste`,
`o RevealInFileManager`, `shift-h/v OpenSplitHorizontal/Vertical`,
`l Open`.

## Git panel

Context `GitPanel && ChangesList && !GitBranchSelector &&
!GitRepositorySelector` — the string the base keymap uses. These four are
panel-local (handled by the panel element, not the workspace); everything
on `, g` is workspace-registered and fires from anywhere:

`r RestoreFile`, `shift-h FileHistory`, `shift-d RestoreTrackedFiles`,
`t TrashUntrackedFiles`.

## Pane and dock navigation

`alt+h/j/k/l` and `ctrl+h/j/k/l` jump focus to the neighbouring pane *or*
dock. `ctrl-w h/j/k/l` already did this between panes; the Dock blocks
extend it into docks (see vim docs).

- `Editor && VimControl && !menu`: both alt and ctrl halves.
- `Editor && vim_mode == insert`: alt only — `ctrl-h` is what many
  terminals send for backspace.
- `Dock`: alt only — `ctrl-h` backspace, `ctrl-j` accept-line, `ctrl-k`
  kill-line, `ctrl-l` clear-screen would otherwise be swallowed.
- `Dock && !Terminal`: ctrl half plus `ctrl-w hjkl` reachable from inside
  a dock.

## Rebanked defaults

`ctrl-h/j/k/l` used to mean buffer-replace / bottom-dock / (nothing) /
select-line. New homes: `ctrl-shift-h = buffer_search::DeployReplace`
(was `ctrl-h`), `alt-shift-l = editor::SelectLine` (was `ctrl-l`),
`ctrl-alt-shift-j = workspace::ToggleBottomDock` (was `ctrl-j`).

## Preview (` , p`) and close (` , q`)

- `Editor && extension == md`: `, p = markdown::OpenPreviewToTheSide`.
- Tabular (`csv/tsv/ssv/psv/jsonl/ndjson`): `, p =
  tabular_data::OpenPreviewToTheSide`.
- `Editor && extension == svg`: `, p = svg::OpenPreviewToTheSide`.
- `Workspace`: `, q = pane::CloseActiveItem`.

Draft blocks previously kept commented (`Workspace : →
command_palette::Toggle` with its `ctrl-shift-p` unbind, plus a `ctrl-w q`
unbind) were removed with the config comments; add them here if wanted.
