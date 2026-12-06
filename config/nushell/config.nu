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
# Sets $env.COMPL_DATA_DIR and installs the external completer closure. The
# tack fix below wraps this completer (as `previous`), so tack still works.
source /home/maikel/Projects/compl/config/completer.nu
source /home/maikel/Projects/compl/config/menu.nu

# --- Fix deprecated external completer (Nushell 0.117) -----------------------
# NixOS's vendor autoload `tack.nu` registers a legacy `{|spans| ...}` completer,
# which Nushell 0.117 warns about (`spans` is deprecated in favour of the
# `place`/`buffer` record). Re-wrap it with the modern signature, preserving
# tack's behavior and delegating everything else to the previous completer.
let previous_completer = ($env.config.completions.external.completer? | default null)
if $previous_completer != null {
    $env.config.completions.external.completer = {|place, buffer|
        let spans = $place.command
        if ($spans | first | default '') == 'tack' {
            COMPLETE=nu ^tack -- ...($spans | skip 1) | from json
        } else {
            do $previous_completer $spans
        }
    }
}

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
