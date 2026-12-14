{
  generatedFiles,
  mkCheck,
  pkgs,
}:
let
  inherit (pkgs) lib;
  root = ./..;
  nuFiles = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions [
      (root + "/.nu-lint.toml")
      (lib.fileset.fileFilter (file: file.hasExt "nu") root)
    ];
  };
  pyFiles = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.fileFilter (file: file.hasExt "py") root;
  };
  zshFiles = lib.fileset.toSource {
    inherit root;
    fileset = root + "/dotfiles/zsh";
  };
  suppressionFiles = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.difference (lib.fileset.unions [
      (root + "/.envrc")
      (root + "/dotfiles/bash")
      (root + "/dotfiles/zsh")
      (lib.fileset.fileFilter (file: file.hasExt "nix") root)
      (lib.fileset.fileFilter (file: file.hasExt "py") root)
      (lib.fileset.fileFilter (file: file.hasExt "nu") root)
      (lib.fileset.fileFilter (file: file.hasExt "sh") root)
      (lib.fileset.fileFilter (file: file.hasExt "bash") root)
      (lib.fileset.fileFilter (file: file.hasExt "js") root)
      (lib.fileset.fileFilter (file: file.hasExt "ts") root)
    ]) generatedFiles;
  };
in
{
  nu-lint = mkCheck "nu-lint" [ pkgs.findutils pkgs.nu-lint ] ''
    cd ${nuFiles}
    status=0
    output=$(find . -name '*.nu' -print0 | xargs -0 nu-lint -c .nu-lint.toml -f compact 2>&1) || status=$?
    echo "$output"
    test "$status" -eq 0
    echo "$output" | grep -qx '0 violations'
  '';

  ty = mkCheck "ty-check" [ pkgs.findutils pkgs.ty ] ''
    cd ${pyFiles}
    find . -name '*.py' -print0 | xargs -0 ty check
  '';

  zsh = mkCheck "zsh-syntax" [ pkgs.zsh ] ''
    cd ${zshFiles}
    zsh -n dotfiles/zsh/zshrc
  '';

  no-suppressions = mkCheck "no-suppressions" [ pkgs.ripgrep ] ''
    cd ${suppressionFiles}
    status=0
    rg -n '(#|//)[[:space:]]*(ast-grep-ignore|biome-ignore|noqa\b|ruff:[[:space:]]*noqa|shellcheck[[:space:]]+disable=|nu-lint-ignore|type:[[:space:]]*ignore|ty:[[:space:]]*ignore|strictix:[[:space:]]*disable|strictix[-_:]?ignore)' . || status=$?
    test "$status" -eq 1
  '';
}
