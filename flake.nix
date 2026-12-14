{
  description = "NixOS, WSL, and nix-darwin configurations";

  outputs =
    { self }:
    let
      inputs = (import ./.tack) // {
        inherit self;
      };
      inherit (inputs.nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      perSystem = import ./nix/pkgs.nix { inherit inputs; };
      forAllSystems = f: lib.genAttrs systems (system: f (perSystem system));
      specialArgsFor =
        system:
        let
          ps = perSystem system;
        in
        {
          inherit inputs;
          inherit (ps) inputPackages;
        };
      mkApp = drv: {
        type = "app";
        program = lib.getExe drv;
      };
      nixosConfigurations = {
        citrus = lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = specialArgsFor "x86_64-linux";
          modules = [ ./hosts/citrus ];
        };
        rubus = lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = specialArgsFor "x86_64-linux";
          modules = [ ./hosts/rubus.nix ];
        };
      };
      darwinConfigurations.malus = inputs.nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = specialArgsFor "aarch64-darwin";
        modules = [ ./hosts/malus.nix ];
      };
      packagesFor = ps: import ./nix/packages.nix (ps // { inherit inputs; });
      formatterFor = ps: import ./nix/formatter.nix ps;
    in
    {
      inherit nixosConfigurations darwinConfigurations;
      packages = forAllSystems (ps: (packagesFor ps).packages);
      formatter = forAllSystems formatterFor;
      apps = forAllSystems (ps: {
        tack = mkApp ps.inputPackages.tack.tack;
        update = mkApp (packagesFor ps).updatePackages;
      });
      devShells = forAllSystems (
        ps:
        import ./nix/devshell.nix (
          ps
          // {
            inherit (packagesFor ps) packages;
            formatter = formatterFor ps;
          }
        )
      );
      checks = forAllSystems (
        ps:
        import ./nix/checks.nix (
          ps
          // {
            inherit darwinConfigurations nixosConfigurations self;
            inherit (packagesFor ps) updatePackages;
            formatter = formatterFor ps;
          }
        )
      );
    };
}
