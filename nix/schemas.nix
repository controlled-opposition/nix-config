{
  darwinConfigurations,
  nixosConfigurations,
  pkgs,
}:
let
  inherit (pkgs) lib;
  toEntries =
    opts:
    builtins.listToAttrs (
      map (o: {
        inherit (o) name;
        value.type = o.type or "";
      }) (lib.optionAttrSetToDocList opts)
    );
  mergeEntries = optionSets: lib.foldl' (acc: opts: acc // toEntries opts) { } optionSets;
  writeSchema =
    name: entries: pkgs.writeText "${name}-options.json" (builtins.toJSON { options = entries; });

  nixosEntries = mergeEntries [
    nixosConfigurations.citrus.options
    nixosConfigurations.rubus.options
  ];
  darwinEntries = toEntries darwinConfigurations.malus.options;
  commonEntries = builtins.intersectAttrs nixosEntries darwinEntries;
  homeEntries = mergeEntries [
    (nixosConfigurations.citrus.options.home-manager.users.type.nestedTypes.elemType.getSubOptions [ ])
    (darwinConfigurations.malus.options.home-manager.users.type.nestedTypes.elemType.getSubOptions [ ])
  ];
  nixos = writeSchema "nixos" nixosEntries;
  darwin = writeSchema "darwin" darwinEntries;
  common = writeSchema "common" commonEntries;
  home = writeSchema "home" homeEntries;
in
pkgs.writeText "strictix-schemas.toml" ''

  [schemas]
  "hosts/citrus" = "${nixos}"
  "hosts/citrus/home.nix" = "${home}"
  "hosts/rubus" = "${nixos}"
  "hosts/rubus/home.nix" = "${home}"
  "hosts/malus" = "${darwin}"
  "hosts/malus/home.nix" = "${home}"
  "modules/common" = "${common}"
  "modules/nixos" = "${nixos}"
  "modules/darwin" = "${darwin}"
  "modules/home" = "${home}"
''
