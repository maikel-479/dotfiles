# List packages installed in system profile.
# You can use https://search.nixos.org/ to find more packages (and options).
{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    git
    wget
    rustup
    gcc
    gnumake
    nushell
    kitty
    delta
    pkgs.aria2
    inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
