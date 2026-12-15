{ localPackages, pkgs, ... }:
{
  home.packages = [
    pkgs.bun
    pkgs.nodejs
    pkgs.uv
    pkgs.starship
    pkgs.yazi
    pkgs.antidote
    pkgs.obsidian
    localPackages.herdr-bin
    localPackages.claude-code-bin
    localPackages.codex-bin
    localPackages.herdr-app-bin
  ];
}
