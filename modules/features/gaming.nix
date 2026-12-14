{ inputs, ... }:
{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.dolphin-emu
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.epic-games-launcher
      ];

      services.udev.packages = [ pkgs.dolphin-emu ];

      programs = {
        steam = {
          enable = true;
          gamescopeSession.enable = true;
        };
        gamemode.enable = true;
      };
    };
}
