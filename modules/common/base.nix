{
  inputPackages,
  pkgs,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;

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
      pkgs.nh
      pkgs.gh
      inputPackages.tack.tack
      inputPackages.llm-agents.antigravity-cli
      pkgs.openssl
    ];
    variables.EDITOR = "vim";
  };
}
