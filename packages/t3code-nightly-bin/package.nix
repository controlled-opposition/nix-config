{
  lib,
  stdenv,
  stdenvNoCC,
  appimageTools,
  libarchive,
  release,
  tag,
}:
let
  version = lib.strings.removePrefix "v" tag;
  inherit (release) sources;
  inherit (stdenv.hostPlatform) isLinux system;
  pname = "t3code-nightly-bin";
  src = sources.${system} or (throw "${pname}: unsupported system ${system}");
  meta = {
    description = "Nightly desktop app for T3 Code";
    homepage = "https://github.com/pingdotgg/t3code";
    license = lib.licenses.mit;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "t3code-nightly";
  };
  contents = appimageTools.extract {
    inherit pname version src;
    postExtract = "";
  };
  linux = appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: [
      pkgs.libgbm
      pkgs.libsecret
    ];
    extraInstallCommands = ''
      install -d "$out/share/applications" "$out/share/icons/hicolor"
      cp ${contents}/t3code.desktop "$out/share/applications/t3code-nightly.desktop"
      substituteInPlace "$out/share/applications/t3code-nightly.desktop" \
        --replace-fail 'Name=T3 Code (Nightly)' 'Name=T3 Code Nightly' \
        --replace-fail 'Exec=AppRun' 'Exec=t3code-nightly' \
        --replace-fail 'Icon=t3code' 'Icon=t3code-nightly'
      for icon in ${contents}/usr/share/icons/hicolor/*/apps/t3code.png; do
        size="$(basename "$(dirname "$(dirname "$icon")")")"
        install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/t3code-nightly.png"
      done
      ln -s t3code-nightly-bin "$out/bin/t3code-nightly"
      ln -s t3code-nightly-bin "$out/bin/t3code-desktop"
    '';
    meta = meta // {
      platforms = [ "x86_64-linux" ];
    };
  };
  darwin = stdenvNoCC.mkDerivation {
    inherit pname version src;
    nativeBuildInputs = [ libarchive ];
    unpackCmd = ''bsdtar -xf "$curSrc"'';
    sourceRoot = "T3 Code (Nightly).app";
    dontStrip = true;
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/Applications" "$out/bin"
      cp -R . "$out/Applications/T3 Code (Nightly).app"
      ln -s "$out/Applications/T3 Code (Nightly).app/Contents/MacOS/T3 Code (Nightly)" "$out/bin/t3code-nightly"
      ln -s "$out/Applications/T3 Code (Nightly).app/Contents/MacOS/T3 Code (Nightly)" "$out/bin/t3code-desktop"
      runHook postInstall
    '';
    meta = meta // {
      platforms = [ "aarch64-darwin" ];
    };
  };
in
if isLinux then linux else darwin
