{ pkgs, ... }:
{
  home = {
    username = "scout";
    homeDirectory = "/home/scout";
    stateVersion = "26.05";
  };

  programs.tf2 = {
    enable = true;
    hud = {
      name = "rebel-hud";
      files = {
        "resource/ui/HudPlayerHealth.res" = pkgs.writeText "health.res" "replaced\n";
        "#custom/added" = pkgs.writeTextDir "file.res" "added\n";
      };
    };
  };
}
