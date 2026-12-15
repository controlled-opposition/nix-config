{
  inputPackages,
  localPackages,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/common/base.nix
    ../../modules/common/fonts.nix
    ../../modules/common/home-manager.nix
    ../../modules/nixos/base.nix
    ../../modules/nixos/shell.nix
    ../../modules/nixos/tailscale.nix
    ../../modules/nixos/desktop-kde.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/flatpak.nix
    ./hardware.nix
  ];

  users.users.rick = {
    isNormalUser = true;
    description = "rick";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.bashInteractive;
  };

  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "rick" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  home-manager.users.rick.imports = [
    ./home.nix
  ];

  networking = {
    hostName = "citrus";
    networkmanager.enable = true;
  };

  systemd.network.wait-online.enable = false;

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  nix.settings = {
    auto-optimise-store = true;
    fallback = true;
    extra-substituters = [
      "https://nyx-cache.chaotic.cx/"
      "https://nix-community.cachix.org"
      "https://wvhulle.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "wvhulle.cachix.org-1:heXx8DZMiRsKUx6l1TxNoF+Nmtmz66QEdsonQzc1ir0="
    ];
  };

  environment.systemPackages = [
    pkgs.nh
    pkgs.gh
    localPackages.t3code-nightly-bin
    pkgs.wl-clipboard
    pkgs.unrar
    inputPackages.quadra.quadra
  ];

  programs = {
    nix-ld.enable = true;
    firefox.enable = true;
  };

  system.stateVersion = "26.05";
}
