{
  lib,
  stdenvNoCC,
  release,
  autoPatchelfHook,
}:
let
  inherit (release) sources;
  inherit (stdenvNoCC.hostPlatform) isLinux system;
in
stdenvNoCC.mkDerivation {
  pname = "codex-bin";
  inherit (release) version;

  src = sources.${system} or (throw "codex-bin: unsupported system ${system}");

  sourceRoot = "source";
  unpackCmd = ''mkdir source && tar -xf "$curSrc" -C source'';
  dontStrip = true;

  nativeBuildInputs = lib.lists.optional isLinux autoPatchelfHook;

  appendRunpaths = lib.lists.optionals isLinux [
    "$ORIGIN"
    "$ORIGIN/.."
    "$ORIGIN/../lib"
  ];

  autoPatchelfIgnoreMissingDeps = [ "*" ];

  dontAutoPatchelf = true;

  postFixup = lib.strings.optionalString isLinux ''
    autoPatchelf -- $out/codex-resources/voice
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin codex-path codex-resources codex-package.json $out/
    runHook postInstall
  '';

  meta = {
    description = "Codex CLI prebuilt binary";
    homepage = "https://github.com/openai/codex";
    license = lib.licenses.asl20;
    platforms = lib.attrsets.attrNames sources;
    sourceProvenance = lib.lists.singleton lib.sourceTypes.binaryNativeCode;
    mainProgram = "codex";
  };
}
