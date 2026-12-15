# Repository instructions

## Rules

- Preserve unrelated working-tree changes.
- Check for `.jj/` before running VCS commands; in a colocated Jujutsu repo, use `jj`, not `git` (status, diffs, commits, history).
- Do not add code comments unless asked.
- Do not add content to `README.md` (formatting is fine). Add other docs only when requested; link to config files instead of duplicating options or shortcuts.
- Update `AGENTS.md` when hosts, layout, or validation commands change.
- Never activate a configuration on a different machine.
- Do not weaken, disable, suppress, exclude, or remove validation rules to make an implementation pass without explicit user approval.

## Layout

| Path                                                                                                                                                                                                                                                               | Purpose                                                                                                   |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| [`.tack/`](./.tack/)                                                                                                                                                                                                                                               | Tack pins, lock, and generated Nix resolver imported by [`flake.nix`](./flake.nix)                        |
| `nix/`                                                                                                                                                                                                                                                             | Flake infrastructure (pkgs/overlays, packages, formatter, devShell, generated `strictix` schemas, checks) |
| `modules/common/`                                                                                                                                                                                                                                                  | Shared NixOS + nix-darwin modules (no OS branching)                                                       |
| `modules/nixos/`                                                                                                                                                                                                                                                   | NixOS feature modules                                                                                     |
| `modules/darwin/`                                                                                                                                                                                                                                                  | nix-darwin feature modules                                                                                |
| `modules/home/`                                                                                                                                                                                                                                                    | Home Manager feature modules                                                                              |
| `hosts/`                                                                                                                                                                                                                                                           | Host entrypoints (`citrus`, `rubus`, `malus`) and host-specific hardware/user/Home Manager settings       |
| `packages/<name>/package.nix`                                                                                                                                                                                                                                      | Derivations for release artifacts pinned in Tack’s `packages` group                                       |
| [`treefmt.toml`](./treefmt.toml), [`sgconfig.yml`](./sgconfig.yml), [`rules/`](./rules/), [`strictix.toml`](./strictix.toml), [`.strictixignore`](./.strictixignore), [`biome.json`](./biome.json), [`ruff.toml`](./ruff.toml), [`.nu-lint.toml`](./.nu-lint.toml) | Formatting, complexity, flatness, and language lint configs enforced by `nix flake check`                 |
| [`mise.toml`](./mise.toml), [`dotfiles/`](./dotfiles/)                                                                                                                                                                                                             | Bash/zsh/Emacs startup files and Ghostty, Starship, mise, and Pi configs                                  |

- Keep Emacs packages/runtime state and Pi credentials/sessions/downloaded packages machine-local.
- Manage Pi settings with Home Manager; install executables with NixOS, nix-darwin, or Home Manager; add Pi extensions only when requested.

## Hosts

| Host     | System config                | Home Manager user | System switch                 |
| -------- | ---------------------------- | ----------------- | ----------------------------- |
| `citrus` | `nixosConfigurations.citrus` | `rick`            | `nh os switch . -H citrus`    |
| `rubus`  | `nixosConfigurations.rubus`  | `weasel`          | `nh os switch . -H rubus`     |
| `malus`  | `darwinConfigurations.malus` | `everick`         | `nh darwin switch . -H malus` |

## Validate

Run `mise run validate` from the repository root. The task in [`mise.toml`](./mise.toml) formats and lints the repository, checks the flake, and evaluates every host's system and Home Manager configurations without activating them.

## Activate (matching machine only)

Run `mise run switch` (or the switch command in the **Hosts** table; prefer [`nh`](https://github.com/nix-community/nh) without `sudo`) to activate the system and Home Manager together, then apply mise dotfiles.

### Apply mise dotfiles

Switch the system first so Home Manager releases old links. Inspect and back up conflicts before applying. Avoid `--force` on unmanaged files. (`mise install` alone does not apply dotfiles.)

```sh
mise trust ./mise.toml
mise bootstrap repos apply --dry-run && mise bootstrap repos apply
mise bootstrap dotfiles apply --dry-run && mise bootstrap --only repos,dotfiles
mise bootstrap dotfiles status
```

To refresh upstream Emacs startup copies in `~/.emacs.d` without touching packages or runtime state:

```sh
mise bootstrap --only repos,dotfiles --update
```

## Update dependencies

1. `tack look` to preview pin updates.
2. `mise run bump` updates all Tack pins. Use `nix run .#update` for package pins only; it also runs the [Epic Games Launcher update hook](./packages/epic-games-launcher/package.nix) to resolve the download redirect before Tack locks the versioned URL. For other selected pins, run `tack update <pins...>`, updating both platform pins together for multi-platform packages.
3. Review [`.tack/pins.toml`](./.tack/pins.toml) and [`.tack/pins.lock.json`](./.tack/pins.lock.json) diffs, then run **Validate**.

If Tack is not installed or its version differs from the repository pin, use `nix run .#tack -- <command>`.

When changing the Tack version in [`.tack/pins.toml`](./.tack/pins.toml), update the `tack` pin and refresh the resolver with `nix run .#tack -- init --resolver` so it is generated by the newly pinned version.

## Commits and PRs

- Commit subjects: short, lower-case, imperative (e.g., `add desktop packages`), focused.
- PRs: name affected hosts/users, summarize behavior and pin changes, list validation/rebuild commands, and add screenshots only for visible desktop/editor/wallpaper changes.
