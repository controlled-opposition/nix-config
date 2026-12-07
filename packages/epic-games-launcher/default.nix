{
  lib,
  appimageTools,
  callPackage,
  fetchurl,
  bash,
  coreutils,
  gnugrep,
  gnused,
  util-linux,
  makeWrapper,
  umu-launcher,
}:
let
  pname = "epic-games-launcher";
  version = "0.130.0+ge0f031e";
  src = fetchurl {
    url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/${
      lib.replaceStrings [ "+" ] [ "%2B" ] version
    }/Linux/EpicGamesLauncher-x86_64.AppImage";
    hash = "sha256-90JImWtCgARa4uLMTEXJhZRioAm7LFW39KMuJ3DqYT4=";
  };
  contents = appimageTools.extract { inherit pname version src; };
  eglUmu = fetchurl {
    url = "https://raw.githubusercontent.com/Open-Wine-Components/egl-umu/98a8fba298911915b7e98cb45018c41d1836603e/egl-umu";
    hash = "sha256-IZC9U1dOpkDj+P/EYbiU3N9pYYvI89lN0yOoRVZm61U=";
  };
  eglUmuPath = lib.makeBinPath [
    coreutils
    gnugrep
    gnused
    util-linux
  ];
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraPkgs = pkgs: [
    pkgs.python3
    pkgs.gnutls
  ];

  extraInstallCommands = ''
    mkdir -p "$out/libexec"
    mv "$out/bin/epic-games-launcher" "$out/libexec/EpicGamesLauncher"
    install -m755 ${eglUmu} "$out/libexec/egl-umu"
    substituteInPlace "$out/libexec/egl-umu" \
      --replace-fail '#!/bin/bash' '#!${lib.getExe bash}' \
      --replace-fail 'EGL_UMU_VERSION=1' 'EGL_UMU_VERSION=1
    export PATH="${eglUmuPath}:$PATH"
    : "''${EGL_PROTON_PIN:=GE-Proton}"' \
      --replace-fail 'for u in /usr/bin/umu-run' 'for u in ${lib.getExe umu-launcher} /usr/bin/umu-run' \
      --replace-fail 'case "$launcher" in /usr/bin/EpicGamesLauncher) ;; *) conf_set EGL_LAUNCHER "$launcher" ;; esac' \
        'sync_runtimes "${contents}/usr/bin/EpicGamesLauncher"'
    makeWrapper "$out/libexec/egl-umu" "$out/bin/epic-games-launcher" \
      --set EGL_LAUNCHER "$out/libexec/EpicGamesLauncher"

    install -Dm644 ${contents}/epic-games-launcher.desktop "$out/share/applications/epic-games-launcher.desktop"
    substituteInPlace "$out/share/applications/epic-games-launcher.desktop" \
      --replace-fail 'Exec=EpicGamesLauncher' 'Exec=epic-games-launcher'
    cp -r ${contents}/usr/share/icons "$out/share/"
  '';

  passthru.updateScript = [
    (lib.getExe (callPackage ../../scripts/updater/update-package.nix { }))
    "epic"
    "packages/epic-games-launcher/default.nix"
  ];

  meta = {
    description = "Epic Games Launcher for Linux";
    homepage = "https://launcher.epicgames.com/";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
