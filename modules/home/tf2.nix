{
  programs.tf2 = {
    enable = true;
    hud.name = "darhud";
    settings = {
      hud_combattext_batching = true;
      hud_fastswitch = true;
      sensitivity = 1.29;
      tf_hud_target_id_disable_floating_health = true;
      tf_scoreboard_mouse_mode = 1;
      tf_simple_disguise_menu = true;
      tf_use_min_viewmodels = true;
      viewmodel_fov = 70;
      zoom_sensitivity_ratio = 0.793471;
    };
    hitSound = {
      enable = true;
      sound = "default";
      volume = 1;
      pitch = {
        lowDamage = 100;
        highDamage = 100;
      };
    };
    killSound = {
      enable = true;
      sound = "default";
      volume = 1;
      pitch = {
        lowDamage = 100;
        highDamage = 100;
      };
    };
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
      binds.default = {
        SHIFT = "+duck";
        CTRL = null;
        ALT = null;
        MOUSE5 = "+use_action_slot_item";
        h = null;
        "[" = "kill";
        "]" = "explode";
        F3 = "show_matchmaking";
        UPARROW = "load_itempreset 0";
        LEFTARROW = "load_itempreset 1";
        DOWNARROW = "load_itempreset 2";
        RIGHTARROW = "load_itempreset 3";
      };
    };
  };
}
