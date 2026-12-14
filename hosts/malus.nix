{ pkgs, ... }:
{
  imports = [
    ../modules/common/fonts.nix
    ../modules/darwin/base.nix
    ../modules/darwin/shell.nix
    ../modules/darwin/tailscale.nix
    ../modules/darwin/homebrew.nix
    ../modules/darwin/users/everick.nix
  ];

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
