{ inputs, ... }:
{
  imports = [
    inputs.determinate.darwinModules.default
    inputs.home-manager.darwinModules.home-manager
    ../common/base.nix
    ../common/home-manager.nix
  ];
}
