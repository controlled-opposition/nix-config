{ inputs, ... }:
{
  home-manager.sharedModules = [ inputs.nix-fortress.homeModules.default ];
}
