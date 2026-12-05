{ inputs, ... }:
{
  imports = [
    inputs.determinate.nixosModules.default
    inputs.laminix.nixosModules.default
    inputs.bootvine.nixosModules.default
    inputs.flyline.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    ../../modules/system/common.nix
    ../../modules/system/fonts
    ../../modules/system/home-manager.nix

    ./bootloader.nix
    ./configuration.nix
    ./desktop.nix
    ./flatpak.nix
    ./gaming.nix
    ./graphics.nix
    ./hardware-configuration.nix
    ./locale.nix
    ./networking.nix
    ./nix.nix
    ./peripherals.nix
    ./users.nix
  ];

  home-manager.users.rick = import ../../home/rick;
}
