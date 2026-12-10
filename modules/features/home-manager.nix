{ config, inputs, ... }:
{
  flake.modules.generic.home-manager = {
    environment.pathsToLink = [ "/share/antidote" ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
    };
  };

  flake.modules.nixos.home-manager.imports = [
    inputs.home-manager.nixosModules.home-manager
    config.flake.modules.generic.home-manager
  ];

  flake.modules.darwin.home-manager.imports = [
    inputs.home-manager.darwinModules.home-manager
    config.flake.modules.generic.home-manager
  ];
}
