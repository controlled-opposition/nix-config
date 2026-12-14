{ inputPackages, pkgs, ... }:
{
  programs = {
    direnv = {
      enable = true;
      silent = true;
      enableNushellIntegration = true;
    };

    ghostty = {
      enable = true;
      package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
    };

    mise = {
      enable = true;
      package = inputPackages.self.mise-bin;
      enableNushellIntegration = true;
    };

    nushell = {
      enable = true;
      loadSessionVariables = true;
    };

    starship = {
      enable = true;
      enableNushellIntegration = true;
    };

    zoxide = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
