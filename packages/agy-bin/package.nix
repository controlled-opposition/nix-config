{
  lib,
  stdenvNoCC,
  makeBinaryWrapper,
  release,
}:
let
  inherit (release) version sources;
  inherit (stdenvNoCC.hostPlatform) system;
in
stdenvNoCC.mkDerivation {
  pname = "agy-bin";
  inherit version;

  src = sources.${system} or (throw "agy-bin: unsupported system ${system}");

  sourceRoot = "source";
  unpackCmd = ''mkdir source && tar -xf "$curSrc" -C source'';
  dontPatchELF = true;
  dontStrip = true;

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 antigravity "$out/libexec/antigravity"
    makeWrapper "$out/libexec/antigravity" "$out/bin/agy" \
      --set AGY_CLI_DISABLE_AUTO_UPDATE true
    ln -s agy "$out/bin/antigravity"
    runHook postInstall
  '';

  meta = {
    description = "Google Antigravity CLI prebuilt binary";
    homepage = "https://github.com/google-antigravity/antigravity-cli";
    license = lib.licenses.unfree;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "agy";
  };
}
