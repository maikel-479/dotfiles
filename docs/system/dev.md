# Development environments

Source: `home/modules/dev.nix`.

Per-project tooling. Each project carries its own `flake.nix` and is
entered automatically; nothing project-specific is installed into the
user profile.

## What the module sets

```nix
programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};

home.packages = [ pkgs.devenv pkgs.jdk21 pkgs.tlaplus ];

home.file.".local/share/tla/tla2tools.jar".source =
  "${pkgs.tlaplus}/share/java/tla2tools.jar";
```

### direnv

`enable = true` puts `direnv` in the Home Manager profile by itself —
do not also list it in `home/pkgs.nix`, that duplicates it. It also writes
the direnvrc under the XDG config dir and sets `DIRENV_CONFIG`.

`nix-direnv.enable = true` is **required here**, not an optimisation.

direnv's own stdlib is built into the binary (`direnv stdlib` prints
it), so it is always present. What is *not* present is
`direnv_version` and `direnv_layout_dir`. Those come from
`nix-direnv`, and `devenv direnvrc` calls both:

```bash
if ! has direnv_version || ! direnv_version "$REQUIRED_DIRENV_VERSION"; then
  log_error "base direnv version is older than the required v2.21.3."
  exit 1
fi
layout_dir=$(direnv_layout_dir)
```

With `nix-direnv` off, that `exit 1` happens inside
`eval "$(devenv direnvrc)"`, so it kills the `eval` subshell only. The
rest of the `.envrc` still runs and still "succeeds". The result is a
silent failure:

```
direnv: loading ~/projects/thing/.envrc
direnv: error command 'node' not found on PATH '…'
```

That second line is `direnv exec` complaining after the fact, not the
cause. Nothing above it reports an error. If a `.envrc` loads but the
environment is unchanged, check `nix-direnv.enable` first.

`nix-direnv` also caches, so entering a directory does not re-evaluate
the flake each time.

The option is `programs.direnv.nix-direnv.enable`. The older
`programs.direnv.nix.enable` no longer exists in `nixos-unstable` and
fails evaluation. There is no `dirtyState` option either;
`nix-direnv` provides that behaviour itself.

### devenv

`devenv` sits in `home.packages`, from `home/modules/dev.nix`, not
directly in `home/pkgs.nix`. It belongs to this user only, and is
documented with its module. See `docs/packages.md` for the placement
rule across files.

`jdk21` and `tlaplus` are installed alongside it for TLA+ work.
`tests/tla` reads the jar from `~/.local/share/tla` unless
`TLA2TOOLS_JAR` is set, so the module links `tla2tools.jar` there.

## Project layout

```
flake.nix      # nix develop — plain flakes, no devenv
devenv.nix     # devenv shell — packages, scripts, tasks
devenv.yaml    # devenv inputs
.envrc         # direnv entry point
```

Two entry points, same environment. `nix develop` needs only a flake;
`devenv shell` additionally gives scripts and tasks. Either is
sufficient — a project can ship one, the other, or both.

`flake.nix` should import its package list from the same file
`devenv.nix` uses, so the two cannot drift:

```nix
packages = import ./nix/tools.nix { inherit pkgs; };   # devenv.nix
packages = import ./nix/tools.nix { inherit pkgs; };   # flake.nix
```

## Use

```bash
cd ~/projects/thing
direnv allow          # once per project, after reviewing .envrc
node --version       # the project shell is already active
```

`direnv allow` is required once because direnv refuses to run an
untrusted `.envrc`. `direnv revoke` removes the trust.

Inside the project, `devenv shell` enters the same environment by hand
when direnv is not in play (a subshell that did not inherit the hook, a
container, CI).

## Interlock with the user profile

While `devenv` was installed with `nix profile install`, it sat in
`~/.nix-profile`. A second copy in the hand-managed user profile
shadows the one this module installs and survives a rebuild, which
makes version drift hard to spot. After activating this module,
remove it from the hand-managed profile:

```bash
nix profile remove devenv
```

The same trap applies to `direnv` and `nix-direnv`: installing those by
hand produces a `direnv` that has no nix-direnv, which shadows the
working one and fails silently on every `.envrc`.

## What is deliberately not here

No language runtime, no `nodejs`, no build toolchain in `home/pkgs.nix`.
A project pins its own dependencies, and a profile-wide copy would
shadow that pin. Tools needed outside any project — `git`, `wget`,
`git-lfs`, `neovim` — stay in the recovery set (`docs/packages.md`).

The one exception is `nixd`/`nil` in `home/modules/zed.nix`: Zed calls those
as a language server over the whole system, so they are not a project
dependency.