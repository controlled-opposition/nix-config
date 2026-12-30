{
  inputs,
  inputPackages,
  pkgs,
  ...
}:
let
  inherit (pkgs) lib;
  inherit (inputPackages.tack) tack;
  release =
    pins:
    let
      names = builtins.attrValues pins;
      versions = lib.lists.unique (map (name: inputs._meta.${name}.version) names);
      version = builtins.head versions;
    in
    if builtins.length versions != 1 || version == null then
      throw "Tack pins ${lib.strings.concatStringsSep ", " names} must agree on a release version"
    else
      {
        inherit version;
        sources = lib.attrsets.mapAttrs (_: name: inputs.${name}) pins;
      };
  mkReleasePackage =
    path: pins:
    pkgs.callPackage path {
      release = release pins;
    };
  epicVersion = builtins.match ".*/EGLv2/([0-9.]+)%2Bg([0-9a-f]+)/Linux/EpicGamesLauncher-x86_64[.]AppImage" inputs._meta.epic-games-launcher.url;
  allPackages = {
    blood-bin = mkReleasePackage ../packages/blood-bin/package.nix {
      x86_64-linux = "blood-linux";
      aarch64-darwin = "blood-macos";
    };
    epic-games-launcher = pkgs.callPackage ../packages/epic-games-launcher/package.nix {
      release = {
        version =
          if epicVersion == null then
            throw "Unexpected URL for the Epic Games Launcher Tack pin"
          else
            "${builtins.elemAt epicVersion 0}+g${builtins.elemAt epicVersion 1}";
        sources.x86_64-linux = inputs.epic-games-launcher;
      };
      eglUmu = inputs.egl-umu;
      inherit tack;
    };
    mise-bin = mkReleasePackage ../packages/mise-bin/package.nix {
      x86_64-linux = "mise-linux";
      aarch64-darwin = "mise-macos";
    };
    notlogi-bin = mkReleasePackage ../packages/notlogi-bin/package.nix {
      x86_64-linux = "notlogi-linux";
    };
    omniwm-bin = pkgs.callPackage ../packages/omniwm-bin/package.nix {
      release = release { aarch64-darwin = "omniwm-macos"; };
    };
    tern-bin = mkReleasePackage ../packages/tern-bin/package.nix {
      x86_64-linux = "tern-linux";
      aarch64-darwin = "tern-macos";
    };
    turbo-clicker-bin = mkReleasePackage ../packages/turbo-clicker-bin/package.nix {
      x86_64-linux = "turbo-clicker-linux";
    };
  };
  updatePackages = pkgs.writeShellApplication {
    name = "update-packages";
    runtimeInputs = [ tack ];
    text = ''
      tack update packages --exclude epic-games-launcher
      exec ${allPackages.epic-games-launcher.updateScript}
    '';
  };
in
{
  packages = lib.attrsets.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) allPackages;
  inherit updatePackages;
}
