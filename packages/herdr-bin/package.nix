{
  lib,
  stdenvNoCC,
  release,
}:
let
  inherit (release) version sources;
  inherit (stdenvNoCC.hostPlatform) system;
in
stdenvNoCC.mkDerivation {
  pname = "herdr-bin";
  inherit version;

  src = sources.${system} or (throw "herdr-bin: unsupported system ${system}");

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/herdr"
    runHook postInstall
  '';

  meta = {
    description = "herdr prebuilt binary";
    homepage = "https://github.com/herdrdev/herdr";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "herdr";
  };
}
