{ pkgs, ... }:
{
  imports = [
    ../../modules/common/base.nix
    ../../modules/common/home-manager.nix
    ../../modules/nixos/base.nix
    ../../modules/nixos/wsl.nix
  ];

  wsl.defaultUser = "weasel";

  home-manager.users.weasel.imports = [
    ./home.nix
  ];

  networking.hostName = "rubus";

  environment.systemPackages = [
    pkgs.cmake
    pkgs.gcc
    pkgs.gnumake
  ];

  services.pulseaudio.enable = true;

  system.stateVersion = "25.11";
}
