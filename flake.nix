{
  description = "NixOS, WSL, and nix-darwin configurations";

  outputs =
    { self }:
    let
      inputs = (import ./.tack) // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
