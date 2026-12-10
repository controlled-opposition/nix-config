{ config, ... }:
let
  username = "everick";
in
{
  flake.modules.darwin.everick =
    { pkgs, ... }:
    {
      users.users.${username} = {
        home = "/Users/${username}";
        uid = 501;
        shell = pkgs.bashInteractive;
      };

      system.primaryUser = username;
      users.knownUsers = [ username ];

      home-manager.users.${username}.imports = [
        config.flake.modules.homeManager.everick
      ];
    };

  flake.modules.homeManager.everick =
    { pkgs, ... }:
    {
      imports = [
        config.flake.modules.homeManager.base
        config.flake.modules.homeManager.emacs
        config.flake.modules.homeManager.omniwm
      ];

      home = {
        stateVersion = "25.11";

        packages = builtins.attrValues {
          inherit (pkgs)
            discord
            obsidian
            zoom-us
            ;
        };
      };
    };
}
