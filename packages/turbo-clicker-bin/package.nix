{
  lib,
  stdenv,
  release,
  autoPatchelfHook,
  fontconfig,
  libxkbcommon,
  qt6,
}:
let
  inherit (release) version sources;
  inherit (stdenv.hostPlatform) system;
in
stdenv.mkDerivation {
  pname = "turbo-clicker-bin";
  inherit version;

  src = sources.${system} or (throw "turbo-clicker-bin: unsupported system ${system}");

  unpackCmd = ''tar -xf "$curSrc"'';

  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    fontconfig
    libxkbcommon
    qt6.qtbase
    qt6.qtwayland
  ];

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 turbo-clicker $out/bin/turbo-clicker
    install -Dm644 io.github.heathcliff26.turbo-clicker.desktop $out/share/applications/io.github.heathcliff26.turbo-clicker.desktop
    install -Dm644 io.github.heathcliff26.turbo-clicker.svg $out/share/icons/hicolor/scalable/apps/io.github.heathcliff26.turbo-clicker.svg
    runHook postInstall
  '';

  meta = {
    description = "GUI based auto-clicker for Linux";
    homepage = "https://github.com/heathcliff26/turbo-clicker";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "turbo-clicker";
  };
}
