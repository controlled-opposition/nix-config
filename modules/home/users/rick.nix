{ inputPackages, pkgs, ... }:
{
  imports = [
    ../base.nix
    ../emacs.nix
    ../wallpaper.nix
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
