use std/util "path add"

path add "~/.local/bin"
path add ($nu.home-dir | path join ".opencode" "bin")
path add "/run/current-system/sw/bin"
path add ($nu.home-dir | path join ".cargo" "bin")
const ___X_CMD_ROOT = '/home/maikel/.x-cmd.root'; source $"($___X_CMD_ROOT)/local/data/nu/rc.nu";

# Transitional fallback: plaintext .env (gitignored, 0600). Remove this
# block and delete .env once a rebuild activates the oo7 overlay below.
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

# Secrets live in oo7 (Secret Service; see modules/desktop/secrets.nix).
# Overlay oo7 values on top of the .env fallback above.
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

# Local starship build with the warm prompt daemon.
$env.STARSHIP_DAEMON = 1
$env.STARSHIP_DAEMON_MAX_AGE_MS = 2000
