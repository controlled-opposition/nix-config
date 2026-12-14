{ inputPackages, ... }:
{
  programs.omniwm = {
    enable = true;
    package = inputPackages.self.omniwm-bin;
  };
}
