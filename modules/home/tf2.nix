{
  programs.tf2 = {
    enable = true;
    mastercomfig = {
      enable = true;
      preset = "high";
      addons = [
        "flat-mouse"
        "no-tutorial"
      ];
      modules = {
        post_processing = "off";
        anti_aliasing = "off";
        sprays = "on";
        gibs = "off";
        ragdolls = "high";
        texture_filter = "aniso16x";
        fpscap = "1000";
      };
    };
  };
}
