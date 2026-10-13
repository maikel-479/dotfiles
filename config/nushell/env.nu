use std/util "path add"

path add "~/.local/bin"
path add ($nu.home-dir | path join ".cargo" "bin")
