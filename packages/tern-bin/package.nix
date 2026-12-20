{
  lib,
  stdenv,
  release,
  autoPatchelfHook,
  libarchive,
  alsa-lib,
  libglvnd,
  libpulseaudio,
  libxcb,
  libxkbcommon,
  linux-pam,
  pipewire,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
}:
let
  inherit (release) version sources;
  inherit (stdenv.hostPlatform) system isDarwin;
in
stdenv.mkDerivation {
  pname = "tern-bin";
  inherit version;

  src = sources.${system} or (throw "tern-bin: unsupported system ${system}");

  unpackCmd = ''bsdtar -xf "$curSrc"'';

  sourceRoot = if isDarwin then "Tern.app" else "tern";

  nativeBuildInputs = [ libarchive ] ++ lib.lists.optionals (!isDarwin) [ autoPatchelfHook ];

  buildInputs = lib.lists.optionals (!isDarwin) [
    stdenv.cc.cc.lib
    linux-pam
  ];

  runtimeDependencies = lib.lists.optionals (!isDarwin) [
    alsa-lib
    libglvnd
    libpulseaudio
    libxcb
    libxkbcommon
    linux-pam
    pipewire
    vulkan-loader
    wayland
    webkitgtk_4_1
  ];

  dontStrip = true;
  dontFixup = isDarwin;
  dontAutoPatchelf = true;

  installPhase =
    if isDarwin then
      ''
        runHook preInstall
        mkdir -p $out/Applications $out/bin
        cp -R . $out/Applications/Tern.app
        ln -s $out/Applications/Tern.app/Contents/MacOS/tern $out/bin/tern
        runHook postInstall
      ''
    else
      ''
        runHook preInstall
        install -Dm755 tern $out/bin/tern
        install -Dm644 -t $out/share/licenses/tern LICENSE THIRD-PARTY-NOTICES.txt
        runHook postInstall
      '';

  postFixup = lib.strings.optionalString (!isDarwin) ''
    autoPatchelf $out
    HOME="$TMPDIR/home" XDG_CONFIG_HOME="$TMPDIR/home/.config" XDG_DATA_HOME="$TMPDIR/share" \
      $out/bin/tern register
    cp -r "$TMPDIR/share/applications" "$TMPDIR/share/icons" $out/share/
  '';

  meta = {
    description = "Terminal with the workspace wired in";
    homepage = "https://github.com/stencil-hq/tern";
    license = lib.licenses.mit;
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "tern";
  };
}
