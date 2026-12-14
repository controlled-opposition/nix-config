{
  wsl.defaultUser = "weasel";

  home-manager.users.weasel.imports = [
    ../../home/users/weasel.nix
  ];
}
