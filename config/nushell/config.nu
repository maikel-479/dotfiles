$env.config = {
  edit_mode: "vi",
  show_banner: false,
  buffer_editor: "zed",
  use_kitty_protocol: true,
  shell_integration: {
    # OSC 7 reports cwd to terminals like kitty/iTerm2; OSC 9;9 is a
    # ConEmu/Windows Terminal-only variant that kitty treats as a desktop
    # notification (showing "9;/current/working/path").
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

# starship is installed with `cargo install` because the prompt timeout fix
# is not in nixpkgs; it is intentionally not in `pkgs.nix`. The PATH entry
# below makes the cargo copy win over any system copy.
$env.PATH = (
  $env.PATH
  | if ($in | describe | str starts-with "string") { split row (char esep) } else { $in }
  | prepend ($env.HOME | path join ".cargo" "bin")
  | prepend ($env.HOME | path join ".opencode" "bin")
)

alias ai = atuin ai inline
alias oc = opencode2

source ~/.local/share/nushell/vendor/autoload/completion/atuin.nu

source ~/.local/share/nushell/vendor/autoload/starship.nu
source ~/.local/share/nushell/vendor/autoload/atuin.nu
source ~/.local/share/nushell/vendor/autoload/rio.nu
source ~/.local/share/nushell/vendor/autoload/zoxide.nu

# direnv hook (autoload .envrc in interactive sessions)
# direnv 2.37.1 doesn't provide `direnv hook nu`, so integrate via export json.
$env.config = ($env.config | upsert hooks.pre_prompt (
  $env.config | get -o hooks.pre_prompt | default [] | append {||
    if (which direnv | is-empty) { return }
    let out = (do -i { ^direnv export json } | complete)
    if $out.exit_code != 0 { return }
    let text = ($out.stdout | str trim)
    if $text == "" { return }
    let data = (try { $text | from json } catch { null })
    if ($data == null) { return }
    # Unset vars set to null, then load the rest
    let cols = ($data | columns)
    let to_remove = ($cols | where {|k| ($data | get $k) == null })
    let to_load = ($cols | where {|k| ($data | get $k) != null } | reduce -f {} {|k, acc| $acc | upsert $k ($data | get $k) })
    for k in $to_remove { hide-env -i $k }
    if not ($to_load | is-empty) { load-env $to_load }
  }
))
