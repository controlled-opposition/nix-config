{
  lib,
  appimageTools,
  release,
}:
let
  pname = "notlogi-bin";
  inherit (release) version sources;
  src = sources.x86_64-linux or (throw "notlogi-bin: unsupported system");
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm644 ${contents}/logimx.desktop "$out/share/applications/logimx.desktop"
    substituteInPlace "$out/share/applications/logimx.desktop" \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=notlogi-bin %U'
    cp -r ${contents}/usr/share/icons "$out/share/"
  '';

  meta = {
    description = "Unofficial mouse and keyboard tools for Logitech devices on Linux";
    homepage = "https://github.com/aabdelghani/notlogi";
    license = lib.licenses.gpl3Plus;
    mainProgram = pname;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
