{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.boot.kernelPackages) kernel;
  inherit (config.system.boot.loader) kernelFile;
  kernelEfi = "${config.boot.loader.efi.efiSysMountPoint}/EFI/nixos/${baseNameOf kernel.outPath}-${kernelFile}.efi";
  signKernel = pkgs.writeShellApplication {
    name = "sign-citrus-kernel";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.sbsigntool
    ];
    text = builtins.readFile ./sign-kernel.sh;
  };
  g60sdEdid = pkgs.runCommand "g60sd-hdmi-edid" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    mkdir -p "$out/lib/firmware/edid"
    python3 ${./edid/g60sd-hdmi.py} ${./edid/g60sd-hdmi-native.bin} \
      "$out/lib/firmware/edid/g60sd-hdmi.bin"
  '';
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.bootvine.nixosModules.default
    inputs.chaotic.nixosModules.cachyos-eac
  ];

  nixpkgs.overlays = [ inputs.chaotic.overlays.default ];

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        editor = false;
        extraInstallCommands = "${lib.meta.getExe signKernel} ${lib.strings.escapeShellArg kernelEfi}";
      };
    };

    kernelPackages = pkgs.linuxPackages_cachyos-lto-znver4;
    initrd.extraFirmwarePaths = [ "edid/g60sd-hdmi.bin" ];
    kernelParams = [ "amdgpu.dcfeaturemask=0x402" ];
  };

  environment.systemPackages = [ pkgs.sbctl ];
  services.bootvine.enable = true;

  chaotic.cachyos-eac.enable = true;
  specialisation.eac.configuration.boot.kernelPackages =
    lib.modules.mkForce pkgs.linuxPackages_cachyos-eac-bin;

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    amdgpu = {
      overdrive.enable = true;
      initrd.enable = true;
    };
    facter.reportPath = ./facter.json;
    display = {
      edid.packages = [ g60sdEdid ];
      outputs."HDMI-A-1".edid = "g60sd-hdmi.bin";
    };
    wooting.enable = true;
    i2c.enable = true;
    bluetooth.enable = true;
  };

  services = {
    crossmacro = {
      enable = true;
      users = [ "rick" ];
    };
    udev = {
      packages = [
        (pkgs.writeTextDir "etc/udev/rules.d/60-logimx.rules" ''
          ACTION=="add", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", TAG+="uaccess", GROUP="input", MODE="0660"
          ACTION=="add", SUBSYSTEM=="hidraw", KERNELS=="*:046D:*", TAG+="uaccess", GROUP="input", MODE="0660"
          KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput", GROUP="input", MODE="0660"
        '')
        (pkgs.writeTextDir "etc/udev/rules.d/69-qudelix-5k.rules" ''
          SUBSYSTEM=="hidraw", ATTRS{idVendor}=="0a12", ATTRS{idProduct}=="4007", TAG+="uaccess"
        '')
      ];
      extraRules = builtins.readFile ./99-citrus.rules;
    };
  };
}
