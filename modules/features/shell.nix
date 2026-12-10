{ inputs, ... }:
{
  flake.modules.nixos.shell = {
    imports = [ inputs.flyline.nixosModules.default ];

    programs.bash.enable = true;
    programs.zsh.enable = true;
    programs.flyline.enable = true;
  };

  flake.modules.darwin.shell =
    { pkgs, ... }:
    let
      flyline = inputs.flyline.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      environment.shells = [ pkgs.bashInteractive ];
      programs.bash = {
        enable = true;
        completion.enable = true;
        interactiveShellInit = ''
          if (( BASH_VERSINFO[0] >= 4 )) && [[ $TERM != dumb ]]; then
            enable -f ${flyline}/lib/libflyline.dylib flyline
          fi
        '';
      };
      programs.zsh.enable = true;
    };

  flake.modules.homeManager.shell =
    { pkgs, ... }:
    {
      programs.direnv = {
        enable = true;
        silent = true;
        enableNushellIntegration = true;
      };

      programs.ghostty = {
        enable = true;
        package =
          if pkgs.stdenv.hostPlatform.system == "aarch64-darwin" then pkgs.ghostty-bin else pkgs.ghostty;
      };

      programs.mise = {
        enable = true;
        package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mise-bin;
        enableNushellIntegration = true;
      };

      programs.nushell = {
        enable = true;
        loadSessionVariables = true;
      };

      programs.starship = {
        enable = true;
        enableNushellIntegration = true;
      };

      programs.zoxide = {
        enable = true;
        enableNushellIntegration = true;
      };
    };
}
