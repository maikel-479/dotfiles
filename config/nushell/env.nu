use std/util "path add"

path add "~/.local/bin"
path add ($nu.home-dir | path join ".opencode" "bin")
path add "/run/current-system/sw/bin"
path add ($nu.home-dir | path join ".cargo" "bin")
const ___X_CMD_ROOT = '/home/maikel/.x-cmd.root'; source $"($___X_CMD_ROOT)/local/data/nu/rc.nu"; # boot up x-cmd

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
