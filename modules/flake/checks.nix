{
  perSystem =
    { pkgs, ... }:
    let
      inherit (pkgs) lib;
      root = ../..;
      nixFiles = lib.fileset.toSource {
        inherit root;
        fileset = lib.fileset.difference (lib.fileset.fileFilter (file: file.hasExt "nix") root) (
          root + "/.tack/default.nix"
        );
      };
    in
    {
      checks = {
        nil =
          pkgs.runCommand "nil-diagnostics"
            {
              nativeBuildInputs = [
                pkgs.findutils
                pkgs.nil
              ];
            }
            ''
              cd ${nixFiles}
              find . -name '*.nix' -print0 | xargs -0 nil diagnostics --deny-warnings --
              touch "$out"
            '';

        nixf-diagnose =
          pkgs.runCommand "nixf-diagnose"
            {
              nativeBuildInputs = [
                pkgs.findutils
                pkgs.nixf-diagnose
              ];
            }
            ''
              cd ${nixFiles}
              find . -name '*.nix' -print0 | xargs -0 nixf-diagnose
              touch "$out"
            '';
      };
    };
}
