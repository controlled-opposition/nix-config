{ inputs, ... }:
{
  imports = [ inputs.flyline.nixosModules.default ];

  programs = {
    bash.enable = true;
    zsh.enable = true;
    flyline.enable = true;
  };
}
