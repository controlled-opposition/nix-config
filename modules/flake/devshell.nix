{ inputs, ... }:
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      apps.tack.program = inputs.tack.packages.${system}.tack;

      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.ast-grep
          pkgs.bun
          config.packages.mise-bin
          pkgs.nil
          pkgs.nixd
          pkgs.nixf-diagnose
          pkgs.nu-lint
          pkgs.ruff
          pkgs.shellcheck
          pkgs.shfmt
          inputs.strictix.packages.${system}.default
          config.treefmt.build.wrapper
        ];
      };
    };
}
