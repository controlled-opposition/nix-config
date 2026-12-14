{ inputs, ... }:
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  wsl = {
    enable = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;
  };
}
