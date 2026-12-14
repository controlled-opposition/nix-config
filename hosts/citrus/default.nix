{ inputPackages, pkgs, ... }:
{
  imports = [
    ../../modules/common/fonts.nix
    ../../modules/nixos/base.nix
    ../../modules/nixos/shell.nix
    ../../modules/nixos/tailscale.nix
    ../../modules/nixos/desktop-kde.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/flatpak.nix
    ../../modules/nixos/users/rick.nix
    ./hardware.nix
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

  environment.systemPackages =
    builtins.attrValues {
      inherit (pkgs)
        nh
        gh
        t3code
        wl-clipboard
        unrar
        ;
    }
    ++ [
      inputPackages.quadra.quadra
    ];

  programs = {
    nix-ld.enable = true;
    firefox.enable = true;
  };

  system.stateVersion = "26.05";
}
