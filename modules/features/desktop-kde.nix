{ inputs, ... }:
{
  flake.modules.nixos.desktop-kde = {
    imports = [ inputs.laminix.nixosModules.default ];

    environment.laminix.enable = true;
    programs.kde-pim.enable = false;

    services = {
      desktopManager.plasma6.enable = true;
      displayManager.plasma-login-manager.enable = true;
    };
  };
}
