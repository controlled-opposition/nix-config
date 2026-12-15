{ pkgs, ... }:
{
  imports = [
    ../../modules/home/base.nix
    ../../modules/home/shell.nix
    ../../modules/home/vcs.nix
    ../../modules/home/dev-tools.nix
    ../../modules/home/pi.nix
  ];

  home = {
    stateVersion = "25.11";

    packages = [
      pkgs.jujutsu
      pkgs.nh
      pkgs.obsidian
      pkgs.spotify-player
      pkgs.tmux
      pkgs.zellij
    ];
  };
}
