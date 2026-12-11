{ config, inputs, ... }:
{
  flake.modules.generic.base =
    { lib, pkgs, ... }:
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
        ]
        ++ lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap;
        variables.EDITOR = "vim";
      };
    };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      imports = [
        config.flake.modules.homeManager.shell
        config.flake.modules.homeManager.vcs
        config.flake.modules.homeManager.dev-tools
        config.flake.modules.homeManager.pi
      ];

      home.packages = [
        pkgs.bun
        pkgs.nodejs
        pkgs.uv
        pkgs.starship
        pkgs.yazi
        pkgs.antidote
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.herdr-bin
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.claude-code-bin
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.herdr-app-bin
      ];
    };
}
