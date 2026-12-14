{ inputs, ... }:
{
  flake.modules.nixos.shell = {
    imports = [ inputs.flyline.nixosModules.default ];

    programs = {
      bash.enable = true;
      zsh.enable = true;
      flyline.enable = true;
    };
  };

  flake.modules.darwin.shell =
    { pkgs, ... }:
    let
      flyline = inputs.flyline.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      environment.shells = [ pkgs.bashInteractive ];
      programs = {
        bash = {
          enable = true;
          completion.enable = true;
          interactiveShellInit = ''
            if (( BASH_VERSINFO[0] >= 4 )) && [[ $TERM != dumb ]]; then
              enable -f ${flyline}/lib/libflyline.dylib flyline
            fi
          '';
        };
        zsh.enable = true;
      };
    };

  flake.modules.homeManager.shell =
    { pkgs, ... }:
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
          package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mise-bin;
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
    };
}
