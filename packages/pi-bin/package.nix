{
  lib,
  stdenvNoCC,
  release,
  autoPatchelfHook,
  libxcb,
}:
let
  inherit (release) version sources;
  inherit (stdenvNoCC.hostPlatform) system;
in
stdenvNoCC.mkDerivation {
  pname = "pi-bin";
  inherit version;

  src = sources.${system} or (throw "pi-bin: unsupported system ${system}");

  sourceRoot = "pi";
  unpackCmd = ''tar -xf "$curSrc"'';

  dontStrip = true;

  nativeBuildInputs = lib.lists.optional stdenvNoCC.hostPlatform.isLinux autoPatchelfHook;

  buildInputs = lib.lists.optional stdenvNoCC.hostPlatform.isLinux libxcb;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/pi $out/bin
    cp -r . $out/lib/pi
    ln -s $out/lib/pi/pi $out/bin/pi
    runHook postInstall
  '';

  meta = {
    description = "pi prebuilt binary";
    homepage = "https://github.com/earendil-works/pi";
    license = lib.licenses.mit;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "pi";
  };
}
