{
  formatter,
  inputPackages,
  localPackages,
  pkgs,
  ...
}:
{
  default = pkgs.mkShellNoCC {
    packages = [
      pkgs.ast-grep
      pkgs.biome
      pkgs.bun
      localPackages.mise-bin
      inputPackages.nib.default
      pkgs.nufmt
      pkgs.nu-lint
      pkgs.ruff
      pkgs.shellcheck
      pkgs.shfmt
      pkgs.tombi
      pkgs.ty
      formatter
    ];
  };
}
