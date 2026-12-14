{ pkgs, ... }:
let
  statixFix = pkgs.writeShellApplication {
    name = "statix-fix";
    runtimeInputs = [ pkgs.statix ];
    text = ''
      for file in "$@"; do
        statix fix "$file"
      done
    '';
  };
in
pkgs.treefmt.withConfig {
  configFile = ../treefmt.toml;
  runtimeInputs = [
    pkgs.biome
    pkgs.deadnix
    pkgs.nixfmt
    pkgs.ruff
    pkgs.shellcheck
    pkgs.shfmt
    statixFix
    pkgs.taplo
  ];
}
