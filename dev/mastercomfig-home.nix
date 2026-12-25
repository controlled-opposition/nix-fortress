{
  home = {
    username = "scout";
    homeDirectory = "/home/scout";
    stateVersion = "26.05";
  };

  programs.tf2 = {
    enable = true;
    cfg."overrides/autoexec" = "fov_desired 90";
    mastercomfig = {
      enable = true;
      preset = "high";
      addons = [
        "flat-mouse"
        "no-tutorial"
      ];
      modules = {
        gibs = "off";
        fpscap = "1000";
        ragdolls = "custom";
        snapshot_buffer = "custom";
      };
    };
  };
}
