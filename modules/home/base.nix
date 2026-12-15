{ localPackages, pkgs, ... }:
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
    localPackages.herdr-bin
    localPackages.claude-code-bin
    localPackages.codex-bin
    localPackages.herdr-app-bin
  ];
}
