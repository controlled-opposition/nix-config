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
      weapons.default = {
        crosshair = "zeeq_plus";
        muzzleFlash = false;
        shells = false;
        tracers = false;
        explosion = "electrocuted_red_flash";
        playerExplosion = "electrocuted_blue_flash";
      };
      crosshair.default = {
        color = {
          red = 255;
          green = 255;
          blue = 255;
        };
        alpha = 255;
      };
    };
  };
}
