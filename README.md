# nix-config

| Machine                    | Type              | System     | User                                        |
| -------------------------- | ----------------- | ---------- | ------------------------------------------- |
| [citrus](./hosts/citrus/)  | Desktop PC        | NixOS      | [rick](./modules/home/users/rick.nix)       |
| [rubus](./hosts/rubus.nix) | Windows PC (WSL)  | NixOS-WSL  | [weasel](./modules/home/users/weasel.nix)   |
| [malus](./hosts/malus.nix) | Apple Silicon Mac | nix-darwin | [everick](./modules/home/users/everick.nix) |
