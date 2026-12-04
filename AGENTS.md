# Repository instructions

## Rules

- Preserve unrelated working-tree changes.
- Check for `.jj/` before running VCS commands; in a colocated Jujutsu repo, use `jj`, not `git` (status, diffs, commits, history).
- Do not add code comments unless asked.
- Do not add content to `README.md` (formatting is fine). Add other docs only when requested; link to config files instead of duplicating options or shortcuts.
- Update `AGENTS.md` when hosts, layout, or validation commands change.
- Never activate a configuration on a different machine.

## Layout

| Path | Purpose |
| --- | --- |
| `hosts/<name>/` | Machine settings (named after exported config key); assemble features and users in `default.nix`, not `flake.nix` |
| `home/<user>/` | User settings (named after `home-manager.users` key) |
| [`.tack/`](./.tack/) | Tack pins, lock, and generated Nix resolver; `flake.nix` exposes the outputs without managing dependencies |
| `modules/flake/` | flake-parts modules imported from `flake.nix` (`perSystem` for per-system outputs, `flake` for configurations) |
| `modules/system/`, `modules/nixos/`, `modules/home/` | Shared system, NixOS-only, and Home Manager modules (import explicitly) |
| `packages/` | Release-pinned packages; each must define `passthru.updateScript` |
| [`mise.toml`](./mise.toml), [`dotfiles/`](./dotfiles/) | zsh/Emacs startup files and Pi's `mcp.json` |

- Keep Emacs packages/runtime state and Pi credentials/sessions/downloaded packages machine-local.
- Manage Pi settings with Home Manager; install executables with NixOS, nix-darwin, or Home Manager; add Pi extensions only when requested.

## Hosts

| Host | System config | Home config | System switch |
| --- | --- | --- | --- |
| `citrus` | `nixosConfigurations.citrus` | `rick@citrus` | `nh os switch . -H citrus` |
| `rubus` | `nixosConfigurations.rubus` | `weasel@rubus` | `nh os switch . -H rubus` |
| `malus` | `darwinConfigurations.malus` | `everick@malus` | `nh darwin switch . -H malus` |

## Validate

Run from the repository root (no separate test suite):

1. `nix fmt` (treefmt-nix via [`flake.nix`](./flake.nix))
2. `rg --files -0 -g '*.nix' | xargs -0 nil diagnostics --deny-warnings --`
3. `nix flake check`
4. Evaluate affected configs without activating:
   - System: `nix eval .#<system-config>.config.system.build.toplevel.drvPath`
   - Home: `nix eval '.#homeConfigurations."<home-config>".activationPackage.drvPath'`

## Activate (matching machine only)

Prefer [`nh`](https://github.com/nix-community/nh) when supported; run without `sudo`. Switch system before Home Manager, then apply mise dotfiles.

- System: see **Hosts** table above
- Home: `nh home switch . -c '<home-config>' -b backup`

### Apply mise dotfiles

Switch Home Manager first so it releases old links. Inspect/back up conflicts before applying; avoid `--force` on unmanaged files. (`mise install` alone does not apply dotfiles.)

```sh
mise trust ./mise.toml
mise bootstrap repos apply --dry-run && mise bootstrap repos apply
mise bootstrap dotfiles apply --dry-run && mise bootstrap --only repos,dotfiles
mise bootstrap dotfiles status
```

To refresh upstream Emacs startup copies in `~/.emacs.d` without touching packages or runtime state:
`mise bootstrap --only repos,dotfiles --update`

## Update dependencies

1. `nix run .#tack -- look` to preview pin updates.
2. `mise run update` updates all Tack pins and `packages/` via `passthru.updateScript`. For selected pins, run `nix run .#tack -- update <pins...>`.
3. Review [`.tack/pins.lock.json`](./.tack/pins.lock.json) and `packages/` diffs, then run **Validate**.

When changing the Tack version in [`.tack/pins.toml`](./.tack/pins.toml), update the `tack` pin and refresh the resolver with `nix run .#tack -- init --resolver`.

## Commits and PRs

- Commit subjects: short, lower-case, imperative (e.g., `add desktop packages`), focused.
- PRs: name affected hosts/users, summarize behavior and pin changes, list validation/rebuild commands, and add screenshots only for visible desktop/editor/wallpaper changes.
