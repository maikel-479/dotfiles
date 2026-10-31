use std/util "path add"

path add "~/.local/bin"
path add "/run/current-system/sw/bin"
path add ($nu.home-dir | path join ".cargo" "bin")
const ___X_CMD_ROOT = '/home/maikel/.x-cmd.root'; source $"($___X_CMD_ROOT)/local/data/nu/rc.nu"; # boot up x-cmd
