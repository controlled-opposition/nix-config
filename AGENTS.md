# Repository instructions

## Rules

- Preserve unrelated working-tree changes.
- Never activate a configuration on a different machine.
- Do not weaken, disable, suppress, exclude, or remove validation rules without explicit user approval.
- Do not add content to `README.md` (formatting is fine). Add other docs only when requested; link to config files instead of duplicating options or shortcuts.
- Keep Pi credentials, sessions, and downloaded packages machine-local. Manage Pi settings with Home Manager, install executables with NixOS/nix-darwin/Home Manager, and add Pi extensions only when requested.

## Workflows

- **Validate:** `mise run validate` (formats, lints, checks the flake, and evaluates all hosts without activating).
- **Activate (matching machine only):** `mise run switch` (prefers [`nh`](https://github.com/nix-community/nh) without `sudo`). See [`mise.toml`](./mise.toml) and `hosts/`.
- **Apply mise dotfiles:** switch first so Home Manager releases old links, inspect and back up conflicts, and avoid `--force` on unmanaged files:

  ```sh
  mise trust ./mise.toml
  mise bootstrap dotfiles apply --dry-run && mise bootstrap dotfiles apply
  mise bootstrap dotfiles status
  ```

- **Update Tack pins:** run `tack look` to preview, `mise run bump` for all pins, or `nix run .#update` for package pins only (runs the [Epic Games Launcher update hook](./packages/epic-games-launcher/package.nix)). For selected pins, run `tack update <pins...>` (update both platform pins together). Use `nix run .#tack -- <command>` if `tack` is missing or version-mismatched. After changing the `tack` pin in [`.tack/pins.toml`](./.tack/pins.toml), run `nix run .#tack -- init --resolver`.

## Commits and PRs

- Commit subjects: short, lower-case, imperative (e.g., `add desktop packages`), focused.
- PRs: name affected hosts/users, summarize behavior and pin changes, list validation/rebuild commands, and add screenshots only for visible desktop/editor/wallpaper changes.
