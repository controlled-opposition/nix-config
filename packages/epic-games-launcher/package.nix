{
  lib,
  appimageTools,
  release,
  eglUmu,
  bash,
  coreutils,
  gnugrep,
  gnused,
  util-linux,
  makeWrapper,
  umu-launcher,
  writers,
  tack,
}:
let
  pname = "epic-games-launcher";
  inherit (release) version;
  src = release.sources.x86_64-linux;
  contents = appimageTools.extract { inherit pname version src; };
  eglUmuPath = lib.makeBinPath [
    coreutils
    gnugrep
    gnused
    util-linux
  ];
  updater = writers.writeNu "update-epic-games-launcher" { } ''
    def release-url []: nothing -> string {
        let endpoint = 'https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncher-x86_64.AppImage'
        let response = (http head --full --max-time 30sec --redirect-mode manual $endpoint)
        if $response.status? not-in [301 302 303 307 308] {
            error make --unspanned {msg: 'Expected a redirect from the Epic Games Launcher download endpoint'}
        }

        let locations = ($response.headers.response | where name == 'location' | get value)
        if ($locations | length) != 1 {
            error make --unspanned {msg: 'Expected exactly one Location header from Epic'}
        }

        let url = ($locations | first | split row --number 2 '?' | first)
        if $url !~ r#'\Ahttps://content-download-egs\.distro\.on\.epicgames\.com/Builds/EGLv2/[0-9]+\.[0-9]+\.[0-9]+%2Bg[0-9a-f]+/Linux/EpicGamesLauncher-x86_64\.AppImage\z'# {
            error make --unspanned {msg: 'Epic returned an unexpected AppImage URL'}
        }
        $url
    }

    def replace-pin-url [url: string]: string -> string {
        let original = $in
        let expected = ($original | from toml | update inputs.packages.epic-games-launcher.url $url)
        let pattern = r#'(?m)^(\[inputs\.packages\.epic-games-launcher\][ \t]*\r?\n(?:[^\[\r\n][^\r\n]*\r?\n)*?url[ \t]*=[ \t]*")[^"\r\n]+(?=")'#
        let updated = ($original | str replace --regex $pattern ("''${1}" + $url))
        if ($updated | from toml) != $expected {
            error make --unspanned {msg: 'Could not replace only the Epic Games Launcher URL in .tack/pins.toml'}
        }
        $updated
    }

    def save-atomically [path: string]: string -> nothing {
        let contents = $in
        let temporary = (mktemp --tmpdir-path ($path | path dirname) 'tmp.XXXXXXXX')
        try {
            cp --preserve [mode] $path $temporary
            $contents | save --force --raw $temporary
            mv --force $temporary $path
        } finally {
            rm --force $temporary
        }
    }

    def main []: nothing -> nothing {
        let pins_path = '.tack/pins.toml'
        let lock_path = '.tack/pins.lock.json'
        let original = (open --raw $pins_path | decode utf-8)
        let original_lock = (open --raw $lock_path | decode utf-8)
        let url = (release-url)
        let updated = ($original | replace-pin-url $url)
        if $updated == $original and $url == ($original_lock | from json).epic-games-launcher?.url? {
            return
        }

        if $updated != $original {
            $updated | save-atomically $pins_path
        }
        try {
            let result = (^${lib.getExe tack} update epic-games-launcher | complete)
            if $result.exit_code != 0 {
                let detail = ([$result.stdout $result.stderr] | str join (char newline) | str trim)
                error make --unspanned {msg: $'Tack failed to update Epic Games Launcher with exit code ($result.exit_code): ($detail)'}
            }
            if (open $lock_path).epic-games-launcher?.url? != $url {
                error make --unspanned {msg: 'Tack did not lock the requested Epic Games Launcher URL'}
            }
            if ($result.stdout | is-not-empty) { print --no-newline $result.stdout }
            if ($result.stderr | is-not-empty) { print --stderr --no-newline $result.stderr }
        } catch {|err|
            if (open --raw $pins_path | decode utf-8) != $original {
                $original | save-atomically $pins_path
            }
            if (open --raw $lock_path | decode utf-8) != $original_lock {
                $original_lock | save-atomically $lock_path
            }
            error make --unspanned {msg: $'Epic Games Launcher update failed: ($err.msg)'}
        }
    }
  '';
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraPkgs = pkgs: [
    pkgs.python3
    pkgs.gnutls
  ];

  extraInstallCommands = ''
    mkdir -p "$out/libexec"
    mv "$out/bin/epic-games-launcher" "$out/libexec/EpicGamesLauncher"
    install -m755 ${eglUmu} "$out/libexec/egl-umu"
    substituteInPlace "$out/libexec/egl-umu" \
      --replace-fail '#!/bin/bash' '#!${lib.getExe bash}' \
      --replace-fail 'EGL_UMU_VERSION=1' 'EGL_UMU_VERSION=1
    export PATH="${eglUmuPath}:$PATH"
    : "''${EGL_PROTON_PIN:=GE-Proton}"' \
      --replace-fail 'for u in /usr/bin/umu-run' 'for u in ${lib.getExe umu-launcher} /usr/bin/umu-run' \
      --replace-fail 'case "$launcher" in /usr/bin/EpicGamesLauncher) ;; *) conf_set EGL_LAUNCHER "$launcher" ;; esac' \
        'sync_runtimes "${contents}/usr/bin/EpicGamesLauncher"'
    makeWrapper "$out/libexec/egl-umu" "$out/bin/epic-games-launcher" \
      --set EGL_LAUNCHER "$out/libexec/EpicGamesLauncher"

    install -Dm644 ${contents}/epic-games-launcher.desktop "$out/share/applications/epic-games-launcher.desktop"
    substituteInPlace "$out/share/applications/epic-games-launcher.desktop" \
      --replace-fail 'Exec=EpicGamesLauncher' 'Exec=epic-games-launcher'
    cp -r ${contents}/usr/share/icons "$out/share/"
  '';

  passthru.updateScript = toString updater;

  meta = {
    description = "Epic Games Launcher for Linux";
    homepage = "https://launcher.epicgames.com/";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
