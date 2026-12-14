{ inputPackages, pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.dolphin-emu
    inputPackages.self.epic-games-launcher
  ];

  services.udev.packages = [ pkgs.dolphin-emu ];

  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    gamemode.enable = true;
  };
}
