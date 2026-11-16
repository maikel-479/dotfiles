$env.config = {
  edit_mode: "vi",
  show_banner: false,
  buffer_editor: "zed",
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
)

alias ai = atuin ai inline

source ~/.local/share/nushell/vendor/autoload/completion/atuin.nu

source ~/.local/share/nushell/vendor/autoload/starship.nu
source ~/.local/share/nushell/vendor/autoload/atuin.nu
source ~/.local/share/nushell/vendor/autoload/rio.nu
