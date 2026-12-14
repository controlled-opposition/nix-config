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
  tombiOffline = pkgs.writeShellApplication {
    name = "tombi-offline";
    runtimeInputs = [ pkgs.tombi ];
    text = ''
      export TOMBI_CACHE_HOME="''${TOMBI_CACHE_HOME:-''${TMPDIR:-/tmp}/tombi-cache}"
      exec tombi "$@"
    '';
  };
in
pkgs.treefmt.withConfig {
  configFile = ../treefmt.toml;
  runtimeInputs = [
    pkgs.biome
    pkgs.deadnix
    pkgs.nixfmt
    pkgs.nufmt
    pkgs.ruff
    pkgs.shellcheck
    pkgs.shfmt
    statixFix
    tombiOffline
  ];
}
