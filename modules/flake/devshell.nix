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
          pkgs.mise
          pkgs.nixd
          config.treefmt.build.wrapper
        ];
      };
    };
}
