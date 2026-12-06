{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  kernel = config.boot.kernelPackages.kernel;
  kernelFile = config.system.boot.loader.kernelFile;
  esp = lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint;
in
{
  imports = [ inputs.chaotic.nixosModules.cachyos-eac ];
  nixpkgs.overlays = [ inputs.chaotic.overlays.default ];

  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      editor = false;
      extraInstallCommands = ''
        kernel=${esp}/EFI/nixos/${lib.escapeShellArg "${builtins.baseNameOf kernel.outPath}-${kernelFile}.efi"}
        cert=/var/lib/sbctl/keys/db/db.pem
        if ! ${lib.getExe' pkgs.sbsigntool "sbverify"} --cert "$cert" "$kernel" >/dev/null 2>&1; then
          ${lib.getExe' pkgs.sbsigntool "sbsign"} --key /var/lib/sbctl/keys/db/db.key --cert "$cert" --output "$kernel.signed" "$kernel"
          ${lib.getExe' pkgs.sbsigntool "sbverify"} --cert "$cert" "$kernel.signed"
          ${lib.getExe' pkgs.coreutils "mv"} -f "$kernel.signed" "$kernel"
        fi
      '';
    };
  };

  environment.systemPackages = [ pkgs.sbctl ];
  services.bootvine.enable = true;

  boot.kernelPackages = inputs.chaotic.legacyPackages.x86_64-linux.linuxPackages_cachyos-lto-znver4;

  chaotic.cachyos-eac.enable = true;
  specialisation.eac.configuration =
    { pkgs, ... }:
    {
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
    };
}
