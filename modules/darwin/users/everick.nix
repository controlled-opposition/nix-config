{ pkgs, ... }:
let
  username = "everick";
in
{
  users = {
    users.${username} = {
      home = "/Users/${username}";
      uid = 501;
      shell = pkgs.bashInteractive;
    };
    knownUsers = [ username ];
  };

  system.primaryUser = username;

  home-manager.users.${username}.imports = [
    ../../home/users/everick.nix
  ];
}
