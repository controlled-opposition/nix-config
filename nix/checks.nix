{
  darwinConfigurations,
  formatter,
  inputPackages,
  nixosConfigurations,
  pkgs,
  self,
  updatePackages,
  ...
}:
let
  inherit (pkgs) lib;
  root = ./..;
  strictix = inputPackages.strictix.default;
  schemas = import ./schemas.nix { inherit darwinConfigurations nixosConfigurations pkgs; };
  generatedFiles = lib.fileset.unions [
    (root + "/.tack/default.nix")
    (root + "/hosts/citrus/hardware-configuration.nix")
  ];
  nixFiles = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.difference (lib.fileset.fileFilter (
      file: file.hasExt "nix"
    ) root) generatedFiles;
  };
  strictixFiles = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions [
      (root + "/strictix.toml")
      (root + "/.strictixignore")
      (root + "/treefmt.toml")
      (root + "/flake.nix")
      (root + "/.tack/default.nix")
      (root + "/hosts")
      (root + "/modules")
      (root + "/nix")
      (root + "/packages")
      (lib.fileset.fileFilter (file: file.hasExt "md") root)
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
    ]) generatedFiles;
  };
  mkCheck =
    name: nativeBuildInputs: script:
    pkgs.runCommandLocal name { inherit nativeBuildInputs; } ''
      ${script}
      touch "$out"
    '';
  scriptChecks = import ./script-checks.nix { inherit generatedFiles mkCheck pkgs; };
in
scriptChecks
// {
  nil = mkCheck "nil-diagnostics" [ pkgs.findutils pkgs.nil ] ''
    cd ${nixFiles}
    find . -name '*.nix' -print0 | xargs -0 nil diagnostics --deny-warnings --
  '';

  nixf-diagnose = mkCheck "nixf-diagnose" [ pkgs.findutils pkgs.nixf-diagnose ] ''
    cd ${nixFiles}
    find . -name '*.nix' -print0 | xargs -0 nixf-diagnose
  '';

  strictix = mkCheck "strictix" [ pkgs.findutils strictix ] ''
    cd ${strictixFiles}
    cat strictix.toml ${schemas} > "$TMPDIR/strictix.toml"
    strictix check --config "$TMPDIR/strictix.toml" .
    stray=$(find . -name '*.md' ! -path './README.md' ! -path './AGENTS.md')
    if [ -n "$stray" ]; then
      printf 'Unexpected Markdown files:\n%s\n' "$stray" >&2
      exit 1
    fi
  '';

  flatness = mkCheck "flatness-check" [ pkgs.ast-grep pkgs.findutils pkgs.gawk ] ''
    cd ${astGrepFiles}
    ast-grep scan
    find . -name '*.nix' -print0 | xargs -0 wc -l | awk '!/ total$/ && $1 > 100 { print $2 ": " $1 " lines (max 100)" > "/dev/stderr"; fail = 1 } END { exit fail }'
  '';

  treefmt = formatter.check self;
  update-packages = updatePackages;
}
