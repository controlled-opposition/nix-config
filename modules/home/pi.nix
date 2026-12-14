{ inputPackages, ... }:
{
  programs.pi-coding-agent = {
    enable = true;
    package = inputPackages.self.pi-bin;
    mutableSettings = true;
    settings = {
      defaultModel = "gpt-6.2-sol";
      defaultProvider = "openai";
      hideThinkingBlock = false;
      npmCommand = [ "bun" ];
      packages = [
        "npm:pi-web-access"
        "npm:@sting8k/pi-vcc"
      ];
      theme = "system";
    };
  };
}
