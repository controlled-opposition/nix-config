{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem.treefmt = {
    programs = {
      biome.enable = true;
      deadnix.enable = true;
      nixfmt.enable = true;
      ruff-check.enable = true;
      ruff-format.enable = true;
      shellcheck = {
        enable = true;
        extra-checks = [ "all" ];
        severity = "warning";
      };
      shfmt = {
        enable = true;
        indent_size = 2;
        simplify = true;
      };
      statix.enable = true;
      taplo.enable = true;
    };
    settings = {
      global.excludes = [
        ".tack/default.nix"
        ".tack/pins.lock.json"
      ];
      formatter = {
        biome.options = [ "--error-on-warnings" ];
        ruff-format.priority = 1;
        ruff-check.priority = 2;
        shellcheck = {
          includes = [ "dotfiles/bash/*" ];
          options = [ "--shell=bash" ];
        };
        shfmt.includes = [ "dotfiles/bash/*" ];
      };
    };
  };
}
