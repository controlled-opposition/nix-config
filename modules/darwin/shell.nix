{ inputPackages, pkgs, ... }:
let
  flyline = inputPackages.flyline.default;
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
}
