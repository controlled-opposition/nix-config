{
  lib,
  appimageTools,
  callPackage,
  fetchurl,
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
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: [
    pkgs.python3
    pkgs.gnutls
  ];

  extraInstallCommands = ''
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
