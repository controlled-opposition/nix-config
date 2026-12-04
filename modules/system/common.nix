{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;
  nix = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  environment = {
    systemPackages = [
      pkgs.vim
      pkgs.micro
      pkgs.wget
      pkgs.yq-go
      pkgs.jq
      pkgs.ripgrep
      pkgs.fd
      pkgs.ast-grep
      pkgs.curl
      pkgs.hyperfine
      pkgs.socat
      inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack
    ];
    variables.EDITOR = "vim";
  };
}
