{
  inputPackages,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/common/base.nix
    ../../modules/common/fonts.nix
    ../../modules/common/home-manager.nix
    ../../modules/nixos/base.nix
    ../../modules/nixos/bash.nix
    ../../modules/nixos/zsh.nix
    ../../modules/nixos/flyline.nix
    ../../modules/nixos/tailscale.nix
    ../../modules/nixos/desktop-kde.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/tf2.nix
    ../../modules/nixos/flatpak.nix
    ../../modules/nixos/virtualization.nix
    ./hardware.nix
  ];

  users.users.rick = {
    isNormalUser = true;
    description = "rick";
    extraGroups = [
      "libvirtd"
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
    extra-substituters = [
      "https://nyx-cache.chaotic.cx/"
      "https://wvhulle.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
      "wvhulle.cachix.org-1:heXx8DZMiRsKUx6l1TxNoF+Nmtmz66QEdsonQzc1ir0="
    ];
  };

  environment.systemPackages = [
    inputPackages.llm-agents.t3code-desktop
    pkgs.wl-clipboard
    pkgs.unrar
    inputPackages.quadra.quadra
  ];

  programs.firefox.enable = true;

  system.stateVersion = "26.05";

  nix.extraOptions = ''
    !include /etc/nix/access-tokens.conf
  '';

}
