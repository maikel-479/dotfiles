$env.config = {
  edit_mode: "vi",
  show_banner: false,
  buffer_editor: "zed",
  use_kitty_protocol: true,
  shell_integration: {
    osc7: true,
    osc9_9: false
  },
  cursor_shape: {
    vi_insert: blink_line,
    vi_normal: block
  },
  history: {
    file_format: sqlite,
    max_size: 1_000_000,
    sync_on_enter: true,
    isolation: true
  }
}

$env.PATH = (
  $env.PATH
  | if ($in | describe | str starts-with "string") { split row (char esep) } else { $in }
  | prepend ($env.HOME | path join ".cargo" "bin")
  | prepend ($env.HOME | path join ".opencode" "bin")
)

alias ai = atuin ai inline
alias oc = opencode2

source ~/.local/share/nushell/vendor/autoload/completion/atuin.nu

# source ~/.local/share/nushell/vendor/autoload/starship.nu
source ~/.local/share/nushell/vendor/autoload/rio.nu
source ~/.local/share/nushell/vendor/autoload/zoxide.nu

# --- compl: JSON-backed coreutils completions --------------------------------
# Sets $env.COMPL_DATA_DIR and installs the external completer closure.
# completer.nu captures and delegates to any previous completer (e.g. the
# vendor-autoload tack.nu legacy wrapper), in either load order.
source /home/maikel/Projects/compl/config/completer.nu
source /home/maikel/Projects/compl/config/menu.nu

# (Older tack-fix block removed: delegation + legacy-bridge handling now live
# inside config/completer.nu, which works whether tack.nu loads before or
# after this config.)

$env.config = ($env.config | upsert hooks.pre_prompt (
  $env.config | get -o hooks.pre_prompt | default [] | append {||
    if (which direnv | is-empty) { return }
    let out = (do -i { ^direnv export json } | complete)
    if $out.exit_code != 0 { return }
    let text = ($out.stdout | str trim)
    if $text == "" { return }
    let data = (try { $text | from json } catch { null })
    if ($data == null) { return }
    let cols = ($data | columns)
    let to_remove = ($cols | where {|k| ($data | get $k) == null })
    let to_load = ($cols | where {|k| ($data | get $k) != null } | reduce -f {} {|k, acc| $acc | upsert $k ($data | get $k) })
    for k in $to_remove { hide-env -i $k }
    if not ($to_load | is-empty) { load-env $to_load }
  }
))
