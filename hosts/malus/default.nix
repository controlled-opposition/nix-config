{ inputs, ... }:
{
  imports = [
    inputs.determinate.darwinModules.default
    inputs.home-manager.darwinModules.home-manager
    ../../modules/system/common.nix
    ../../modules/system/fonts
    ../../modules/system/home-manager.nix

    ./configuration.nix
    ./homebrew.nix
    ./settings.nix
    ./users.nix
  ];

  home-manager.users.everick = import ../../home/everick;
}
