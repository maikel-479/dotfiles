{ pkgs, ... }:
let
  repository = "/home/maikel/.config/system";

  linkOutOfStore =
    name: path:
    pkgs.runCommandLocal name { } "ln -s ${pkgs.lib.escapeShellArg "${repository}/${path}"} $out";
in
{
  users.users.maikel.packages = with pkgs; [
    github-copilot-cli
    nixd
    nil
    nixfmt
    python315FreeThreading
    lua-language-server
    clang
    clang-tools
    gcc
    gdb
    cmake
    ninja
  ];

  programs.nix-ld.libraries = with pkgs; [ ncurses ];

  environment.variables = {
    MANPAGER = "sh -c 'col -bx | zeditor -'";
  };

  home-manager.users.maikel.xdg.configFile = {
    "zed/settings.json".source = linkOutOfStore "zed-settings-symlink" "config/zed/settings.json";

    "zed/keymap.json".source = linkOutOfStore "zed-keymap-symlink" "config/zed/keymap.json";
  };
}
