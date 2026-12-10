{ inputs, ... }:
{
  flake.modules.nixos.citrus-hardware =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kernel = config.boot.kernelPackages.kernel;
      kernelFile = config.system.boot.loader.kernelFile;
      esp = lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint;
      g60sdEdid = pkgs.runCommand "g60sd-hdmi-edid" { nativeBuildInputs = [ pkgs.python3 ]; } ''
        mkdir -p "$out/lib/firmware/edid"
        python3 ${./edid/g60sd-hdmi.py} ${./edid/g60sd-hdmi-native.bin} \
          "$out/lib/firmware/edid/g60sd-hdmi.bin"
      '';
    in
    {
      imports = [
        ./_hardware-configuration.nix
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
            extraInstallCommands = ''
              kernel=${esp}/EFI/nixos/${lib.escapeShellArg "${baseNameOf kernel.outPath}-${kernelFile}.efi"}
              cert=/var/lib/sbctl/keys/db/db.pem
              if ! ${lib.getExe' pkgs.sbsigntool "sbverify"} --cert "$cert" "$kernel" >/dev/null 2>&1; then
                ${lib.getExe' pkgs.sbsigntool "sbsign"} --key /var/lib/sbctl/keys/db/db.key --cert "$cert" --output "$kernel.signed" "$kernel"
                ${lib.getExe' pkgs.sbsigntool "sbverify"} --cert "$cert" "$kernel.signed"
                ${lib.getExe' pkgs.coreutils "mv"} -f "$kernel.signed" "$kernel"
              fi
            '';
          };
        };

        kernelPackages = inputs.chaotic.legacyPackages.x86_64-linux.linuxPackages_cachyos-lto-znver4;
        initrd.extraFirmwarePaths = [ "edid/g60sd-hdmi.bin" ];
        kernelParams = [ "amdgpu.dcfeaturemask=0x402" ];
      };

      environment.systemPackages = [ pkgs.sbctl ];
      services.bootvine.enable = true;

      chaotic.cachyos-eac.enable = true;
      specialisation.eac.configuration =
        { pkgs, ... }:
        {
          boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
        };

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
            (pkgs.writeTextDir "etc/udev/rules.d/69-qudelix-5k.rules" ''
              SUBSYSTEM=="hidraw", ATTRS{idVendor}=="0a12", ATTRS{idProduct}=="4007", TAG+="uaccess"
            '')
          ];
          extraRules = ''
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3710", MODE="0666", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="3710", ATTR{bInterfaceClass}=="03", MODE="0666", TAG+="uaccess", ENV{libsane_matched}="yes"

            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff01", MODE:="0660", GROUP="input", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff01", MODE:="0660", GROUP="input", TAG+="uaccess"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2402", MODE:="0660", GROUP="input", TAG+="uaccess"

            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff02", MODE:="0660", GROUP="input", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff02", MODE:="0660", GROUP="input", TAG+="uaccess"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2403", MODE:="0660", GROUP="input", TAG+="uaccess"

            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="31e3", MODE:="0660", GROUP="input", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="31e3", MODE:="0660", GROUP="input", TAG+="uaccess"

            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff01", TAG+="snap_chromium_chromedriver"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff01", TAG+="snap_chromium_chromium"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2402", TAG+="snap_chromium_chromedriver"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2402", TAG+="snap_chromium_chromium"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff02", TAG+="snap_chromium_chromedriver"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="ff02", TAG+="snap_chromium_chromium"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2403", TAG+="snap_chromium_chromedriver"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="03eb", ATTRS{idProduct}=="2403", TAG+="snap_chromium_chromium"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="31e3", TAG+="snap_chromium_chromedriver"
            SUBSYSTEM=="hidraw", ATTRS{idVendor}=="31e3", TAG+="snap_chromium_chromium"

            ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x8086", ATTR{device}=="0x15f3", TEST=="link/l1_aspm", ATTR{link/l1_aspm}="0"
          '';
        };
      };
    };
}
