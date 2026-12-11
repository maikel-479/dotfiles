use std/util "path add"

path add "~/.local/bin"
path add ($nu.home-dir | path join ".opencode" "bin")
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

# Secrets live in oo7 (Secret Service) on main; overlay them when the CLI is
# present. Each lookup is guarded, so systems without oo7 keep working.
const secret_vars = [
    ATUIN_API_KEY
    CARGO_API_KEY
    FLOWICON_LICENSE_KEY
    GITHUB_API_KEY
    GOOGLE_API_KEY
    INCEPTION_API_KEY
    MIMO_API_KEY
    MISTRAL_API_KEY
    NPM_TOKEN_API_KEY
    OPENROUTER_API_KEY
    SOFA_API_KEY
    VERCEL_API_KEY
]
mut oo7_loaded = {}
for name in $secret_vars {
    let value = try { (^oo7-cli lookup --secret-only $"var=($name)" | str trim) } catch { "" }
    if ($value | str length) > 0 { $oo7_loaded = $oo7_loaded | insert $name $value }
}
if not ($oo7_loaded | is-empty) { load-env $oo7_loaded }
