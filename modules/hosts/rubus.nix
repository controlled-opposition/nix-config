{ config, inputs, ... }:
let
  inherit (config.flake.modules) generic nixos;
in
{
  flake.nixosConfigurations.rubus = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      generic.base
      nixos.base
      nixos.determinate
      nixos.home-manager
      nixos.wsl
      nixos.weasel
      (
        { pkgs, ... }:
        {
          networking.hostName = "rubus";

          nix.settings = {
            extra-substituters = [ "https://nix-community.cachix.org" ];
            extra-trusted-public-keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            ];
          };

          environment.systemPackages = builtins.attrValues {
            inherit (pkgs)
              cmake
              gcc
              gnumake
              ;
          };

          services.pulseaudio.enable = true;
          programs.nix-ld.enable = true;

          system.stateVersion = "25.11";
        }
      )
    ];
  };
}
