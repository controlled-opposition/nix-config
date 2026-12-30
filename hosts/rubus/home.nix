{ pkgs, ... }:
{
  imports = [
    ../../modules/home/base.nix
    ../../modules/home/direnv.nix
    ../../modules/home/mise.nix
    ../../modules/home/starship.nix
    ../../modules/home/zoxide.nix
    ../../modules/home/vcs.nix
    ../../modules/home/dev-tools.nix
    ../../modules/home/blood.nix
    ../../modules/home/pi.nix
  ];

  home = {
    stateVersion = "25.11";

    packages = [
      pkgs.spotify-player
      pkgs.tmux
      pkgs.zellij
    ];
  };
}
