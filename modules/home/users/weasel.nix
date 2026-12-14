{ pkgs, ... }:
{
  imports = [
    ../base.nix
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
