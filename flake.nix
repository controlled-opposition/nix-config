{
  description = "NixOS, WSL, and nix-darwin configurations";

  outputs =
    { self }:
    let
      inputs = import ./.tack;
      inherit (inputs.nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      perSystem = import ./nix/pkgs.nix { inherit inputs; };
      forAllSystems = f: lib.genAttrs systems (system: f (perSystem system));
      packagesFor = ps: import ./nix/packages.nix (ps // { inherit inputs; });
      specialArgsFor =
        system:
        let
          ps = perSystem system;
        in
        {
          inherit inputs;
          inherit (ps) inputPackages;
          localPackages = (packagesFor ps).packages;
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
            localPackages = (packagesFor ps).packages;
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
