{ inputs }:
system: {
  inherit system;
  inputPackages = builtins.mapAttrs (_: input: input.packages.${system} or { }) inputs;
  pkgs = import inputs.nixpkgs {
    inherit system;
    config.allowUnfree = true;
  };
}
