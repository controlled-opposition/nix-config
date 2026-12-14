{ pkgs, ... }:
{
  imports = [
    ../base.nix
  ];

  home = {
    stateVersion = "25.11";

    packages = builtins.attrValues {
      inherit (pkgs)
        jujutsu
        nh
        obsidian
        spotify-player
        tmux
        zellij
        ;
    };
  };
}
