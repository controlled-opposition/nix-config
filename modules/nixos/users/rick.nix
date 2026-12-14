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
    ../../home/users/rick.nix
  ];
}
