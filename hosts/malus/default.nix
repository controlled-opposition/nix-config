{ inputPackages, pkgs, ... }:
{
  imports = [
    ../../modules/common/base.nix
    ../../modules/common/fonts.nix
    ../../modules/common/home-manager.nix
    ../../modules/darwin/base.nix
    ../../modules/darwin/bash.nix
    ../../modules/darwin/zsh.nix
    ../../modules/darwin/tailscale.nix
    ../../modules/darwin/homebrew.nix
  ];

  users = {
    users.everick = {
      home = "/Users/everick";
      uid = 501;
      shell = pkgs.bashInteractive;
    };
    knownUsers = [ "everick" ];
  };

  system.primaryUser = "everick";

  home-manager.users.everick.imports = [
    ./home.nix
  ];

  nixpkgs.hostPlatform.system = "aarch64-darwin";

  determinateNix = {
    enable = true;
    customSettings = {
      auto-optimise-store = true;
      fallback = true;
      extra-substituters = [
        "https://nix-community.cachix.org"
        "https://cache.numtide.com"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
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

  environment.systemPackages = [
    inputPackages.llm-agents.t3code-desktop
  ];

  system.stateVersion = 6;
}
