{ pkgs, ... }:
{
  home = {
    username = "scout";
    homeDirectory = "/home/scout";
    stateVersion = "26.05";
  };

  programs.tf2 = {
    enable = true;
    settings.fov_desired = 80;
    hud = {
      name = "unlisted hud";
      source = "${pkgs.writeTextDir "Flat Hud Red/info.vdf" "unlisted"}/Flat Hud Red";
    };
    cfg = {
      autoexec = "fov_desired 90";
      "overrides/autoexec" = "cl_autoreload 1";
    };
    custom = {
      test-hud = pkgs.runCommand "test-hud" { } ''
        mkdir -p $out/resource
        echo hud > $out/info.vdf
        echo scheme > $out/resource/clientscheme.res
      '';
      "# spaced mod.vpk" = pkgs.writeText "test.vpk" "vpk";
    };
  };
}
