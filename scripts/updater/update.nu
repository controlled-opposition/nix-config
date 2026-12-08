def update-epic [] {
    let endpoint = 'https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncher-x86_64.AppImage'
    let redirect = (^curl --fail --silent --show-error --head --max-time 30 --output /dev/null --write-out '%{redirect_url}' $endpoint | decode utf-8)
    let url = ($redirect | split row '?' | first)
    if $url !~ '^https://content-download-egs\.distro\.on\.epicgames\.com/Builds/EGLv2/[0-9]+\.[0-9]+\.[0-9]+%2Bg[0-9a-f]+/Linux/EpicGamesLauncher-x86_64\.AppImage$' {
        error make --unspanned {msg: $'unexpected Epic Games Launcher URL: ($url)'}
    }

    let path = '.tack/pins.toml'
    let original = (open --raw $path | decode utf-8)
    let pattern = '(?m)^(?<prefix>\[inputs\.epic-games-launcher\]\n(?:[^\[\n][^\n]*\n)*?url = ")[^"\n]+(?="$)'
    if ($original | parse --regex $pattern | length) != 1 {
        error make --unspanned {msg: $'expected one Epic Games Launcher URL in ($path)'}
    }
    let updated = ($original | str replace --regex $pattern ('${prefix}' + $url))
    let locked = (open .tack/pins.lock.json | get epic-games-launcher.url)
    if $updated == $original and $url == $locked {
        return
    }

    $updated | save --force --raw $path
    try {
        ^tack update epic-games-launcher
    } catch {|err|
        $original | save --force --raw $path
        error make --unspanned {msg: $err.msg}
    }
}

def main [] {
    ^tack update packages --exclude epic-games-launcher
    update-epic
}
