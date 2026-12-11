# See docs/system/apps.md (Zed section).
{
  pkgs,
  config,
  lib,
  ...
}:
let
  # The repository is self-hosted at ~/.config/system. Deriving the live
  # path from the managed home directory keeps this module free of a
  # hardcoded username (a relative path would resolve inside the Nix
  # store, hence the absolute path at all — see docs/system/apps.md).
  repository = "${config.home.homeDirectory}/.config/system";

  linkOutOfStore =
    name: path:
    pkgs.runCommandLocal name { } "ln -s ${lib.escapeShellArg "${repository}/${path}"} $out";
in
{
  home.packages = with pkgs; [
    github-copilot-cli
    nixd
    nil
    nixfmt
    python315FreeThreading
    lua-language-server
    clang
    clang-tools # provides clangd, clang-format, etc.
    # No `gcc` alongside: its wrapper ships bin/cc and bin/c++ too, and
    # two wrappers providing the same names break the merged profile env
    # (buildEnv collision). clang is the user-level compiler via
    # CC=CXX in home/home.nix; GNU-specific builds get gcc from their
    # project dev shells instead.
    gdb
    cmake
    ninja
  ];

  home.sessionVariables.MANPAGER = "sh -c 'col -bx | zeditor -'";

  xdg.configFile = {
    "zed/settings.json".source = linkOutOfStore "zed-settings-symlink" "config/zed/settings.json";

    "zed/keymap.json".source = linkOutOfStore "zed-keymap-symlink" "config/zed/keymap.json";
  };
}
