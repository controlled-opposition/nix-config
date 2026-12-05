{ inputs, ... }:
{
  environment.pathsToLink = [ "/share/antidote" ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup";
  };
}
