{
  home = {
    username = "scout";
    homeDirectory = "/home/scout";
    stateVersion = "26.05";
  };

  programs.tf2 = {
    enable = true;
    mastercomfig = {
      enable = true;
      preset = "high";
      weapons = {
        default = {
          crosshair = "crosshair5OL";
          muzzleFlash = false;
          shells = false;
          tracers = false;
          explosion = "electrocuted_red_flash";
        };
        tf_weapon_rocketlauncher.playerExplosion = "stock";
        tf_weapon_sniperrifle = {
          crosshair = "valve_sniper_center_fix";
          muzzleFlash = true;
          scopedCrosshair = "cpma_1";
        };
        tf_weapon_wrench.crosshair = "stock";
      };
      crosshair = {
        default = {
          color = {
            red = 255;
            green = 128;
            blue = 0;
          };
          alpha = 200;
          scale = 32;
        };
        sniper.scale = 24;
      };
    };
  };
}
