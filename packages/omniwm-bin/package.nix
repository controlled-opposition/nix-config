{
  lib,
  stdenvNoCC,
  release,
  libarchive,
}:
stdenvNoCC.mkDerivation {
  pname = "omniwm-bin";
  inherit (release) version;
  src = release.sources.aarch64-darwin;

  sourceRoot = "OmniWM.app";

  # bsdtar preserves the .app code signature; unzip does not.
  unpackCmd = ''
    bsdtar -xf "$curSrc"
  '';

  nativeBuildInputs = [ libarchive ];

  dontStrip = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications $out/bin
    cp -R . $out/Applications/OmniWM.app
    ln -s $out/Applications/OmniWM.app/Contents/MacOS/OmniWM $out/bin/OmniWM
    ln -s $out/Applications/OmniWM.app/Contents/MacOS/omniwmctl $out/bin/omniwmctl
    runHook postInstall
  '';

  meta = {
    description = "Tiling window manager for macOS with Niri-style scrolling and Dwindle layouts";
    homepage = "https://github.com/OmniNull/OmniWM";
    license = lib.licenses.gpl2Only;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "OmniWM";
  };
}
