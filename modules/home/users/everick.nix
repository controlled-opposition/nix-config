{ pkgs, ... }:
{
  imports = [
    ../base.nix
    ../emacs.nix
    ../omniwm.nix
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
