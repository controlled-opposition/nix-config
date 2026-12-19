{ inputPackages, pkgs, ... }:
let
  nibFix = pkgs.writeShellApplication {
    name = "nib-fix";
    runtimeInputs = [ inputPackages.nib.default ];
    text = ''
      for file in "$@"; do
        nib check --fix "$file"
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
    nibFix
    pkgs.biome
    pkgs.nixfmt
    pkgs.nufmt
    pkgs.ruff
    pkgs.shellcheck
    pkgs.shfmt
    tombiOffline
  ];
}
