{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      inherit (pkgs) lib;
      root = ../..;
      strictix = inputs.strictix.packages.${system}.default;
      nixFiles = lib.fileset.toSource {
        inherit root;
        fileset = lib.fileset.difference (lib.fileset.fileFilter (file: file.hasExt "nix") root) (
          root + "/.tack/default.nix"
        );
      };
      nuFiles = lib.fileset.toSource {
        inherit root;
        fileset = lib.fileset.unions [
          (root + "/.nu-lint.toml")
          (lib.fileset.fileFilter (file: file.hasExt "nu") root)
        ];
      };
      astGrepFiles = lib.fileset.toSource {
        inherit root;
        fileset = lib.fileset.difference (lib.fileset.unions [
          (root + "/sgconfig.yml")
          (root + "/rules")
          (root + "/dotfiles/bash")
          (lib.fileset.fileFilter (file: file.hasExt "nix") root)
          (lib.fileset.fileFilter (file: file.hasExt "sh") root)
          (lib.fileset.fileFilter (file: file.hasExt "bash") root)
        ]) (root + "/.tack/default.nix");
      };
      mkCheck =
        name: nativeBuildInputs: script:
        pkgs.runCommand name { inherit nativeBuildInputs; } ''
          ${script}
          touch "$out"
        '';
    in
    {
      checks = {
        nil = mkCheck "nil-diagnostics" [ pkgs.findutils pkgs.nil ] ''
          cd ${nixFiles}
          find . -name '*.nix' -print0 | xargs -0 nil diagnostics --deny-warnings --
        '';

        nixf-diagnose = mkCheck "nixf-diagnose" [ pkgs.findutils pkgs.nixf-diagnose ] ''
          cd ${nixFiles}
          find . -name '*.nix' -print0 | xargs -0 nixf-diagnose
        '';

        strictix = mkCheck "strictix" [ strictix ] ''
          cd ${root}
          strictix check .
        '';

        nu-lint = mkCheck "nu-lint" [ pkgs.findutils pkgs.nu-lint ] ''
          cd ${nuFiles}
          output=$(find . -name '*.nu' -print0 | xargs -0 nu-lint -c .nu-lint.toml -f compact 2>&1)
          echo "$output"
          echo "$output" | grep -qx '0 violations'
        '';

        flatness = mkCheck "flatness-check" [ pkgs.ast-grep pkgs.findutils pkgs.gawk ] ''
          cd ${astGrepFiles}
          ast-grep scan
          find . -name '*.nix' -print0 | xargs -0 wc -l | awk '!/ total$/ && $1 > 100 { print $2 ": " $1 " lines (max 100)" > "/dev/stderr"; fail = 1 } END { exit fail }'
        '';
      };
    };
}
