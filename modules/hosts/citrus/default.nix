{ config, inputs, ... }:
let
  inherit (config.flake.modules) generic nixos;
in
{
  flake.nixosConfigurations.citrus = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      generic.base
      generic.fonts
      nixos.determinate
      nixos.home-manager
      nixos.shell
      nixos.tailscale
      nixos.desktop-kde
      nixos.gaming
      nixos.flatpak
      nixos.rick
      nixos.citrus-hardware
      (
        { pkgs, ... }:
        {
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
              "https://invra.cachix.org"
              "https://wvhulle.cachix.org"
            ];
            extra-trusted-public-keys = [
              "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "invra.cachix.org-1:5lB/b5n5iQVLCbAYfnH5f5ASzqlVB6uKfINHge7lVvk="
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
              inputs.quadra.packages.${pkgs.stdenv.hostPlatform.system}.quadra
            ];

          programs.nix-ld.enable = true;
          programs.firefox.enable = true;

          system.stateVersion = "26.05";
        }
      )
    ];
  };
}
