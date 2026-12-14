{ inputPackages, localPackages, ... }:
{
  environment.pathsToLink = [ "/share/antidote" ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputPackages localPackages; };
  };
}
