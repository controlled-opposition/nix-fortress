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
      addons = [ "null-canceling-movement" ];
      binds = {
        default = {
          w = "+mf";
          MOUSE1 = "+attack";
          MOUSE4 = "voicemenu 0 0";
          SPACE = [
            "+jump"
            "+duck"
          ];
          "'" = [
            "+attack"
            "say_party hi"
          ];
          F10 = null;
          q = "lastinv";
          v = null;
        };
        engineer = {
          q = [
            "cmd destroy 2 0"
            "cmd build 2 0"
          ];
          v = "cmd build 0 0";
        };
        spy.q = "lastdisguise";
      };
    };
  };
}
