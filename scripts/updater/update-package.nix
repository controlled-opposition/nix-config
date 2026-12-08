{
  writeShellApplication,
  curl,
  nushell,
  tack,
  lib,
}:
writeShellApplication {
  name = "update-packages";
  runtimeInputs = [
    curl
    tack
  ];
  text = ''
    exec ${lib.getExe nushell} --no-config-file ${./update.nu} "$@"
  '';
}
