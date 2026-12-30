{
  lib,
  stdenv,
  release,
  autoPatchelfHook,
  makeWrapper,
  clang,
  lld,
}:
let
  inherit (release) version sources;
  inherit (stdenv.hostPlatform) system isDarwin;
  runtimePath = lib.strings.makeBinPath [
    clang
    lld
  ];
in
stdenv.mkDerivation {
  pname = "blood-bin";
  inherit version;

  src = sources.${system} or (throw "blood-bin: unsupported system ${system}");

  unpackCmd = ''tar -xf "$curSrc"'';

  sourceRoot = ".";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.lists.optionals (!isDarwin) [
    autoPatchelfHook
  ];

  dontStrip = true;
  dontFixup = isDarwin;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/blood $out/bin $out/share/licenses/blood
    cp -r blood blood-dev std-store share $out/libexec/blood/
    chmod 755 $out/libexec/blood/blood $out/libexec/blood/blood-dev
    ln -s ../libexec/blood/share/skill $out/share/skill
    ln -s ../libexec/blood/share/guide $out/share/guide
    ln -s ../libexec/blood/share/migrations $out/share/migrations
    install -Dm644 -t $out/share/licenses/blood LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt
    makeWrapper $out/libexec/blood/blood $out/bin/blood \
      --set-default BLOOD_TOOLCHAIN_AUTO 0 \
      --suffix PATH : ${runtimePath}
    makeWrapper $out/libexec/blood/blood-dev $out/bin/blood-dev \
      --set-default BLOOD_TOOLCHAIN_AUTO 0 \
      --suffix PATH : ${runtimePath}
    runHook postInstall
  '';

  meta = {
    description = "Self-hosting, memory-safe systems language built for agent feedback loops";
    homepage = "https://github.com/anomalyco/blood";
    license = lib.licenses.mit;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "blood";
  };
}
