{
  inputPackages,
  localPackages,
  pkgs,
  ...
}:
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
    ../../modules/home/wallpaper.nix
    ../../modules/home/nushell.nix
    ../../modules/home/tern.nix
    ../../modules/home/tf2.nix
  ];

  programs.ghostty.enable = true;

  home = {
    stateVersion = "26.05";

    packages = [
      inputPackages."helium-flake".default
      pkgs.btop
      pkgs.discord
      pkgs.fastfetch
      pkgs.spotify
      pkgs.tmux
      pkgs.vscode
      pkgs.faugus-launcher
      pkgs.zsh
      pkgs.libtool
      pkgs.google-chrome
      pkgs.unsloth-desktop
      localPackages.notlogi-bin
      localPackages.turbo-clicker-bin
    ];
  };
}
