{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    lilex
    nerd-fonts.lilex
    geist-font
    nerd-fonts.geist-mono
  ];
}
