use std/util "path add"

path add "~/.local/bin"
path add ($nu.home-dir | path join ".opencode" "bin")
path add "/run/current-system/sw/bin"
path add ($nu.home-dir | path join ".cargo" "bin")
const ___X_CMD_ROOT = '/home/maikel/.x-cmd.root'; source $"($___X_CMD_ROOT)/local/data/nu/rc.nu";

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
