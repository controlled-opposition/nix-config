{ config, ... }:
{
  flake.modules.nixos.weasel = {
    wsl.defaultUser = "weasel";

    home-manager.users.weasel.imports = [
      config.flake.modules.homeManager.weasel
    ];
  };

  flake.modules.homeManager.weasel =
    { pkgs, ... }:
    {
      imports = [
        config.flake.modules.homeManager.base
      ];

      home = {
        stateVersion = "25.11";

        packages = builtins.attrValues {
          inherit (pkgs)
            jujutsu
            nh
            obsidian
            spotify-player
            tmux
            zellij
            ;
        };
      };
    };
}
