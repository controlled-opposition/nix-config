{ pkgs, ... }:
{
  imports = [
    ../base.nix
    ../emacs.nix
    ../omniwm.nix
  ];

  home = {
    stateVersion = "25.11";

    packages = builtins.attrValues {
      inherit (pkgs)
        discord
        obsidian
        zoom-us
        ;
    };
  };
}
