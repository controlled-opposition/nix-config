{ inputPackages, pkgs, ... }:
{
  home.packages = [
    inputPackages.nib.default
    pkgs.nixfmt
    pkgs.shfmt
    pkgs.shellcheck
    pkgs.rustup
    pkgs.python3
    pkgs.gcc
    pkgs.gnumake
    pkgs.cmake
  ];
}
