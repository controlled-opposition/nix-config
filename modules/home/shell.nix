{ localPackages, ... }:
{
  programs = {
    direnv = {
      enable = true;
      silent = true;
      enableNushellIntegration = true;
    };

    ghostty.enable = true;

    mise = {
      enable = true;
      package = localPackages.mise-bin;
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
