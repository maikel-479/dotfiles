# See docs/system/dev.md (per-project development environments).
{ pkgs, ... }:
{
  # direnv loads a project's environment on `cd`. `nix-direnv` is required,
  # not an optimisation: devenv's direnvrc calls `direnv_version` and
  # `direnv_layout_dir`, which nix-direnv defines and direnv itself does
  # not. Without it the preflight exits inside `eval "$(devenv direnvrc)"`,
  # the .envrc carries on, and the shell keeps an unmodified PATH with no
  # error. It also caches, so a `cd` does not re-evaluate the flake.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # `devenv` is user-only: no system service calls it. It is not in
  # `pkgs.nix` because that list is for tools the system itself needs,
  # and because a per-project tool that pins its own dependencies in
  # `devenv.nix` should not shadow that from the system profile.
  users.users.maikel.packages = [ pkgs.devenv ];
}
