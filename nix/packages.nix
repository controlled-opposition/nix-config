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
    agy-bin = mkReleasePackage ../packages/agy-bin/package.nix {
      x86_64-linux = "agy-linux";
      aarch64-darwin = "agy-macos";
    };
    claude-code-bin = mkReleasePackage ../packages/claude-code-bin/package.nix {
      x86_64-linux = "claude-code-linux";
      aarch64-darwin = "claude-code-macos";
    };
    codex-bin = mkReleasePackage ../packages/codex-bin/package.nix {
      x86_64-linux = "codex-linux";
      aarch64-darwin = "codex-macos";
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
    herdr-app-bin = mkReleasePackage ../packages/herdr-app-bin/package.nix {
      x86_64-linux = "herdr-app-linux";
      aarch64-darwin = "herdr-app-macos";
    };
    herdr-bin = mkReleasePackage ../packages/herdr-bin/package.nix {
      x86_64-linux = "herdr-linux";
      aarch64-darwin = "herdr-macos";
    };
    mise-bin = mkReleasePackage ../packages/mise-bin/package.nix {
      x86_64-linux = "mise-linux";
      aarch64-darwin = "mise-macos";
    };
    omniwm-bin = pkgs.callPackage ../packages/omniwm-bin/package.nix {
      release = release { aarch64-darwin = "omniwm-macos"; };
    };
    pi-bin = mkReleasePackage ../packages/pi-bin/package.nix {
      x86_64-linux = "pi-linux";
      aarch64-darwin = "pi-macos";
    };
    t3code-nightly-bin = pkgs.callPackage ../packages/t3code-nightly-bin/package.nix {
      release = release {
        x86_64-linux = "t3code-nightly-linux";
        aarch64-darwin = "t3code-nightly-macos";
      };
      inherit (inputs._meta.t3code-nightly-linux) tag;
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
