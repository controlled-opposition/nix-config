{
  description = "NixOS, WSL, and nix-darwin configurations";

  outputs =
    { self }:
    let
      inputs = (import ./.tack) // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        ./modules/flake/darwin.nix
        ./modules/flake/devshell.nix
        ./modules/flake/formatter.nix
        ./modules/flake/home.nix
        ./modules/flake/nixos.nix
        ./modules/flake/packages.nix
      ];
    };
}
