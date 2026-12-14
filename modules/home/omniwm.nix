{ localPackages, ... }:
{
  programs.omniwm = {
    enable = true;
    package = localPackages.omniwm-bin;
  };
}
