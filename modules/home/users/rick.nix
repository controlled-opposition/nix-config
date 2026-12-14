{ inputPackages, pkgs, ... }:
{
  imports = [
    ../base.nix
    ../emacs.nix
    ../wallpaper.nix
  ];

  home = {
    stateVersion = "26.05";

    packages = builtins.attrValues {
      helium-flake = inputPackages."helium-flake".default;

      inherit (pkgs)
        btop
        discord
        fastfetch
        obsidian
        spotify
        tmux
        vscode
        faugus-launcher
        jujutsu
        yazi
        zsh
        libtool
        google-chrome
        unsloth-desktop
        ;
    };
  };
}
