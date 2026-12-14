{ pkgs, ... }:
{
  home.packages = [
    pkgs.nixd
    pkgs.nil
    pkgs.nixfmt
    pkgs.shfmt
    pkgs.statix
    pkgs.deadnix
    pkgs.shellcheck
    pkgs.rustup
    pkgs.python3
    pkgs.gcc
    pkgs.gnumake
    pkgs.cmake
  ];
}
