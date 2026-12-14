def release-url []: nothing -> string {
    let endpoint = 'https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncher-x86_64.AppImage'
    let response = (http head --full --max-time 30sec --redirect-mode manual $endpoint)
    if $response.status? not-in [301 302 303 307 308] {
        error make --unspanned {
            msg: 'Expected a redirect from the Epic Games Launcher download endpoint'
        }
    }

    let locations = $response.headers.response | where name == location | get value
    if ($locations | length) != 1 {
        error make --unspanned {msg: 'Expected exactly one Location header from Epic'}
    }

    let url = (
        $locations
        | first
        | split row --number 2 '?'
        | first
    )
    if $url !~ r#'\Ahttps://content-download-egs\.distro\.on\.epicgames\.com/Builds/EGLv2/[0-9]+\.[0-9]+\.[0-9]+%2Bg[0-9a-f]+/Linux/EpicGamesLauncher-x86_64\.AppImage\z'# {
        error make --unspanned {msg: 'Epic returned an unexpected AppImage URL'}
    }
    $url
}

def replace-pin-url [url: string]: string -> string {
    let original = $in
    let expected = $original | from toml | update inputs.packages.epic-games-launcher.url $url
    let pattern = r#'(?m)^(\[inputs\.packages\.epic-games-launcher\][ \t]*\r?\n(?:[^\[\r\n][^\r\n]*\r?\n)*?url[ \t]*=[ \t]*")[^"\r\n]+(?=")'#
    let updated = $original | str replace --regex $pattern ('${1}' + $url)
    if ($updated | from toml) != $expected {
        error make --unspanned {
            msg: 'Could not replace only the Epic Games Launcher URL in .tack/pins.toml'
        }
    }
    $updated
}

def save-atomically [target: path]: string -> nothing {
    let contents = $in
    let temporary = mktemp --tmpdir-path ($target | path dirname) tmp.XXXXXXXX
    try {
        cp --preserve [mode] $target $temporary
        $contents | save --force --raw $temporary
        mv --force $temporary $target
    } finally {
        rm --force $temporary
    }
}

def restore-if-changed [target: path, expected: string]: nothing -> nothing {
    if (open --raw $target | decode utf-8) != $expected {
        $expected | save-atomically $target
    }
}

def run-tack-update [url: string, lock_path: path]: nothing -> nothing {
    let result = tack update epic-games-launcher | complete
    if $result.exit_code != 0 {
        let detail = [$result.stdout $result.stderr] | str join (char newline) | str trim
        error make --unspanned {
            msg: $'Tack failed to update Epic Games Launcher with exit code ($result.exit_code): ($detail)'
        }
    }
    if (open $lock_path).epic-games-launcher?.url? != $url {
        error make --unspanned {msg: 'Tack did not lock the requested Epic Games Launcher URL'}
    }
    if ($result.stdout | is-not-empty) { print --no-newline $result.stdout }
    if ($result.stderr | is-not-empty) { print --stderr --no-newline $result.stderr }
}

def main []: nothing -> nothing {
    let pins_path = '.tack/pins.toml'
    let lock_path = '.tack/pins.lock.json'
    let original = open --raw $pins_path | decode utf-8
    let original_lock = open --raw $lock_path | decode utf-8
    let url = (release-url)
    let updated = $original | replace-pin-url $url
    if $updated == $original and $url == ($original_lock | from json).epic-games-launcher?.url? {
        return
    }

    if $updated != $original {
        $updated | save-atomically $pins_path
    }
    try {
        run-tack-update $url $lock_path
    } catch {|err|
        restore-if-changed $pins_path $original
        restore-if-changed $lock_path $original_lock
        error make --unspanned {msg: $'Epic Games Launcher update failed: ($err.msg)'}
    }
}
