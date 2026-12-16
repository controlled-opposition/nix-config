{ inputs, ... }:
{
  imports = [ inputs.flyline.nixosModules.default ];

  programs.flyline.enable = true;
}
