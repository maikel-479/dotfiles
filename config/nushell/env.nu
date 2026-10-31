use std/util "path add"

path add "~/.local/bin"
# Home Manager profile: where `home.packages` lands on a system whose Nix
# is not managed by NixOS (NixOS also has /run/current-system/sw/bin).
path add ($nu.home-dir | path join ".local" "state" "nix" "profiles" "home-manager" "bin")
path add ($nu.home-dir | path join ".cargo" "bin")
# x-cmd lives in the user's home; the path is derived from $nu.home-dir so
# it is not tied to a machine or username. Requirement: x-cmd must be
# installed (`source` is a parse-time keyword and cannot be skipped).
source $"($nu.home-dir)/.x-cmd.root/local/data/nu/rc.nu"

# Secrets (API keys etc.) live in ~/.config/system/.env as bash-style
# NAME="value" lines; the same file is sourced by config/global/bashrc.
# This file is loaded before config.nu in every session, interactive
# included, so `nu -c` scripts see the keys too. The file is gitignored.
let dot_env = ($env.HOME | path join ".config" "system" ".env")
if ($dot_env | path exists) {
    load-env (
        open --raw $dot_env
        | lines
        | where {|line| ($line | str trim) != "" and not (($line | str trim) | str starts-with "#")}
        | parse -r '^\s*(?<name>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?<value>.*)$'
        | update value {|row| $row.value | str trim -c '"'}
        | transpose -r -d
    )
}
