{ pkgs, ... }:
{
  imports = [
    ../../modules/home/base.nix
    ../../modules/home/shell.nix
    ../../modules/home/vcs.nix
    ../../modules/home/dev-tools.nix
    ../../modules/home/pi.nix
    ../../modules/home/emacs.nix
    ../../modules/home/omniwm.nix
  ];

  programs.ghostty.package = pkgs.ghostty-bin;

  home = {
    stateVersion = "25.11";

    packages = [
      pkgs.discord
      pkgs.obsidian
      pkgs.zoom-us
    ];
  };
}
