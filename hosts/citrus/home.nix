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

  home = {
    stateVersion = "26.05";

    packages = [
      inputPackages."helium-flake".default
      pkgs.btop
      pkgs.discord
      pkgs.fastfetch
      pkgs.obsidian
      pkgs.spotify
      pkgs.tmux
      pkgs.vscode
      pkgs.faugus-launcher
      pkgs.jujutsu
      pkgs.yazi
      pkgs.zsh
      pkgs.libtool
      pkgs.google-chrome
      pkgs.unsloth-desktop
    ];
  };
}
