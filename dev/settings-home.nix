{ pkgs, ... }:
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
    };
    settings = {
      cl_autoreload = true;
      cl_flipviewmodels = false;
      ds_enable = 2;
      ds_prefix = "";
      hud_medicautocallersthreshold = 50;
      sensitivity = 1.29;
    };
    hitSound = {
      enable = true;
      sound = pkgs.writeText "hit.wav" "hit";
      volume = 0.8;
      pitch = {
        lowDamage = 100;
        highDamage = 50;
      };
    };
    killSound = {
      enable = false;
      sound = "retro";
    };
  };
}
