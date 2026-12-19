{
  lib,
  appimageTools,
  release,
  eglUmu,
  bash,
  coreutils,
  gnugrep,
  gnused,
  util-linux,
  makeWrapper,
  umu-launcher,
  writers,
  tack,
}:
let
  pname = "epic-games-launcher";
  inherit (release) version;
  src = release.sources.x86_64-linux;
  contents = appimageTools.extract { inherit pname version src; };
  eglUmuPath = lib.strings.makeBinPath [
    coreutils
    gnugrep
    gnused
    util-linux
  ];
  updater = writers.writeNu "update-epic-games-launcher" {
    makeWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.strings.makeBinPath [ tack ])
    ];
  } ./update.nu;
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
    install -m755 ${eglUmu}/egl-umu "$out/libexec/egl-umu"
    substituteInPlace "$out/libexec/egl-umu" \
      --replace-fail '#!/bin/bash' '#!${lib.meta.getExe bash}' \
      --replace-fail 'EGL_UMU_VERSION=1' 'EGL_UMU_VERSION=1
    export PATH="${eglUmuPath}:$PATH"
    : "''${EGL_PROTON_PIN:=GE-Proton}"' \
      --replace-fail 'for u in /usr/bin/umu-run' 'for u in ${lib.meta.getExe umu-launcher} /usr/bin/umu-run' \
      --replace-fail 'case "$launcher" in /usr/bin/EpicGamesLauncher) ;; *) conf_set EGL_LAUNCHER "$launcher" ;; esac' \
        'sync_runtimes "${contents}/usr/bin/EpicGamesLauncher"'
    makeWrapper "$out/libexec/egl-umu" "$out/bin/epic-games-launcher" \
      --set EGL_LAUNCHER "$out/libexec/EpicGamesLauncher"

    install -Dm644 ${contents}/epic-games-launcher.desktop "$out/share/applications/epic-games-launcher.desktop"
    substituteInPlace "$out/share/applications/epic-games-launcher.desktop" \
      --replace-fail 'Exec=EpicGamesLauncher' 'Exec=epic-games-launcher'
    cp -r ${contents}/usr/share/icons "$out/share/"
  '';

  passthru.updateScript = updater;

  meta = {
    description = "Epic Games Launcher for Linux";
    homepage = "https://launcher.epicgames.com/";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
