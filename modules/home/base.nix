{ inputPackages, pkgs, ... }:
{
  home.packages = [
    pkgs.bun
    pkgs.nodejs
    pkgs.uv
    pkgs.starship
    pkgs.yazi
    pkgs.antidote
    pkgs.obsidian
    inputPackages.llm-agents.herdr
    inputPackages.llm-agents.claude-code
    inputPackages.llm-agents.codex
    inputPackages.llm-agents.herdr-app
  ];
}
