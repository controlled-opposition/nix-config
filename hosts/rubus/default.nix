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

  nix.settings = {
    extra-substituters = [ "https://nix-community.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  environment.systemPackages = [
    pkgs.cmake
    pkgs.gcc
    pkgs.gnumake
  ];

  services.pulseaudio.enable = true;
  programs.nix-ld.enable = true;

  system.stateVersion = "25.11";
}
