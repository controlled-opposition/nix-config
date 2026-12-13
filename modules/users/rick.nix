{ config, inputs, ... }:
{
  flake.modules.nixos.rick =
    { pkgs, ... }:
    {
      users.users.rick = {
        isNormalUser = true;
        description = "rick";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        shell = pkgs.bashInteractive;
      };

      security.sudo.enable = true;
      security.sudo.extraRules = [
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

      home-manager.users.rick.imports = [
        config.flake.modules.homeManager.rick
      ];
    };

  flake.modules.homeManager.rick =
    { pkgs, ... }:
    {
      imports = [
        config.flake.modules.homeManager.base
        config.flake.modules.homeManager.emacs
        config.flake.modules.homeManager.wallpaper
      ];

      home = {
        stateVersion = "26.05";

        packages = builtins.attrValues {
          helium-flake = inputs."helium-flake".packages.${pkgs.stdenv.hostPlatform.system}.default;

          inherit (pkgs)
            btop
            discord
            fastfetch
            obsidian
            spotify
            tmux
            vscode
            faugus-launcher
            jujutsu
            yazi
            zsh
            libtool
            google-chrome
            unsloth-desktop
            ;
        };
      };
    };
}
