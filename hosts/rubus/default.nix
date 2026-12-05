{ inputs, ... }:
{
  imports = [
    inputs.determinate.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    inputs.nixos-wsl.nixosModules.default

    ../../modules/system/common.nix
    ../../modules/system/home-manager.nix

    ./configuration.nix
  ];

  home-manager.users.weasel = import ../../home/weasel;
}
