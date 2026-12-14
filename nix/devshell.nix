{
  formatter,
  inputPackages,
  packages,
  pkgs,
  ...
}:
{
  default = pkgs.mkShellNoCC {
    packages = [
      pkgs.ast-grep
      pkgs.bun
      packages.mise-bin
      pkgs.nil
      pkgs.nixd
      pkgs.nixf-diagnose
      pkgs.nu-lint
      pkgs.ruff
      pkgs.shellcheck
      pkgs.shfmt
      pkgs.ty
      inputPackages.strictix.default
      formatter
    ];
  };
}
