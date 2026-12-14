{ inputPackages, pkgs, ... }:
{
  imports = [
    ./shell.nix
    ./vcs.nix
    ./dev-tools.nix
    ./pi.nix
  ];

  home.packages = [
    pkgs.bun
    pkgs.nodejs
    pkgs.uv
    pkgs.starship
    pkgs.yazi
    pkgs.antidote
    inputPackages.self.herdr-bin
    inputPackages.self.claude-code-bin
    inputPackages.self.herdr-app-bin
  ];
}
