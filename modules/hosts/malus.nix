{ config, inputs, ... }:
let
  inherit (config.flake.modules) darwin generic;
in
{
  flake.darwinConfigurations.malus = inputs.nix-darwin.lib.darwinSystem {
    system = "aarch64-darwin";
    modules = [
      generic.base
      generic.fonts
      darwin.determinate
      darwin.home-manager
      darwin.shell
      darwin.tailscale
      darwin.homebrew
      darwin.everick
      (
        { pkgs, ... }:
        {
          nixpkgs.hostPlatform.system = "aarch64-darwin";

          determinateNix = {
            enable = true;
            customSettings = {
              auto-optimise-store = true;
              extra-substituters = [ "https://nix-community.cachix.org" ];
              extra-trusted-public-keys = [
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              ];
              trusted-users = [ "root" ];
            };
          };

          nix.enable = false;

          networking = {
            hostName = "malus";
            localHostName = "malus";
            computerName = "malus";
          };

          environment.systemPackages = builtins.attrValues {
            inherit (pkgs)
              nh
              gh
              ;
          };

          system.stateVersion = 6;
        }
      )
    ];
  };
}
