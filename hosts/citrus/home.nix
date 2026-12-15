{ inputPackages, pkgs, ... }:
{
  imports = [
    ../../modules/home/base.nix
    ../../modules/home/shell.nix
    ../../modules/home/vcs.nix
    ../../modules/home/dev-tools.nix
    ../../modules/home/pi.nix
    ../../modules/home/emacs.nix
    ../../modules/home/wallpaper.nix
  ];

  programs.ghostty.enable = true;

  home = {
    stateVersion = "26.05";

    packages = [
      inputPackages."helium-flake".default
      pkgs.btop
      pkgs.discord
      pkgs.fastfetch
      pkgs.spotify
      pkgs.tmux
      pkgs.vscode
      pkgs.faugus-launcher
      pkgs.zsh
      pkgs.libtool
      pkgs.google-chrome
      pkgs.unsloth-desktop
    ];
  };
}
