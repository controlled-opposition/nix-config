{ inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      inherit (pkgs) lib;
      tack = inputs.tack.packages.${system}.tack;
      release =
        pins:
        let
          names = builtins.attrValues pins;
          versions = lib.unique (map (name: inputs._meta.${name}.version) names);
          version = builtins.head versions;
        in
        if builtins.length versions != 1 || version == null then
          throw "Tack pins ${lib.concatStringsSep ", " names} must agree on a release version"
        else
          {
            inherit version;
            sources = lib.mapAttrs (_: name: inputs.${name}) pins;
          };
      epicVersion = builtins.match ".*/EGLv2/([0-9.]+)%2Bg([0-9a-f]+)/Linux/EpicGamesLauncher-x86_64[.]AppImage" inputs._meta.epic-games-launcher.url;
      allPackages = {
        claude-code-bin = pkgs.callPackage ../../packages/claude-code-bin/package.nix {
          release = release {
            x86_64-linux = "claude-code-linux";
            aarch64-darwin = "claude-code-macos";
          };
        };
        epic-games-launcher = pkgs.callPackage ../../packages/epic-games-launcher/package.nix {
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
        herdr-app-bin = pkgs.callPackage ../../packages/herdr-app-bin/package.nix {
          release = release {
            x86_64-linux = "herdr-app-linux";
            aarch64-darwin = "herdr-app-macos";
          };
        };
        herdr-bin = pkgs.callPackage ../../packages/herdr-bin/package.nix {
          release = release {
            x86_64-linux = "herdr-linux";
            aarch64-darwin = "herdr-macos";
          };
        };
        mise-bin = pkgs.callPackage ../../packages/mise-bin/package.nix {
          release = release {
            x86_64-linux = "mise-linux";
            aarch64-darwin = "mise-macos";
          };
        };
        omniwm-bin = pkgs.callPackage ../../packages/omniwm-bin/package.nix {
          release = release { aarch64-darwin = "omniwm-macos"; };
        };
        pi-bin = pkgs.callPackage ../../packages/pi-bin/package.nix {
          release = release {
            x86_64-linux = "pi-linux";
            aarch64-darwin = "pi-macos";
          };
        };
      };
    in
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      packages = lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) allPackages;

      apps.update.program = pkgs.writeShellApplication {
        name = "update-packages";
        runtimeInputs = [ tack ];
        text = ''
          tack update packages --exclude epic-games-launcher
          exec ${allPackages.epic-games-launcher.updateScript}
        '';
      };
    };
}
