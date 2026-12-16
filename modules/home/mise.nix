{ localPackages, ... }:
{
  programs.mise = {
    enable = true;
    package = localPackages.mise-bin;
  };
}
