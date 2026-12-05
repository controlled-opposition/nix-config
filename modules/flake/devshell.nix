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
          pkgs.bun
          config.packages.mise-bin
          pkgs.nixd
          config.treefmt.build.wrapper
        ];
      };
    };
}
