{
  flake.modules.homeManager.dev-tools =
    { pkgs, ... }:
    {
      home.packages = builtins.attrValues {
        inherit (pkgs)
          nixd
          nil
          nixfmt
          shfmt
          statix
          deadnix
          shellcheck
          rustup
          python3
          gcc
          gnumake
          cmake
          ;
      };
    };
}
