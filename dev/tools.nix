{ pkgs, nib }:
let
  hash-hud = pkgs.writeShellApplication {
    name = "hash-hud";
    runtimeInputs = [
      pkgs.curl
      pkgs.gawk
      pkgs.gnugrep
      pkgs.gnutar
      pkgs.gzip
      pkgs.jq
    ];
    text = builtins.readFile ./hash-hud.sh;
  };
in
{
  strict-nib = pkgs.writeShellApplication {
    name = "strict-nib";
    runtimeInputs = [ nib ];
    text = builtins.readFile ./strict-nib.sh;
  };

  flatness = pkgs.writeShellApplication {
    name = "flatness";
    runtimeInputs = [
      pkgs.ast-grep
      pkgs.findutils
      pkgs.gawk
    ];
    text = builtins.readFile ./flatness.sh;
  };

  update-mastercomfig = pkgs.writeShellApplication {
    name = "update-mastercomfig";
    runtimeInputs = [
      pkgs.curl
      pkgs.gnugrep
      pkgs.jq
    ];
    text = builtins.readFile ./update-mastercomfig.sh;
  };

  update-weapons = pkgs.writeShellApplication {
    name = "update-weapons";
    runtimeInputs = [
      pkgs.git
      pkgs.jq
      pkgs.python3Minimal
    ];
    runtimeEnv.WEAPON_DATA = ./weapon-data.py;
    text = builtins.readFile ./update-weapons.sh;
  };

  update-settings = pkgs.writeShellApplication {
    name = "update-settings";
    runtimeInputs = [
      pkgs.git
      pkgs.jq
      pkgs.python3Minimal
    ];
    runtimeEnv.SETTINGS_DATA = ./settings-data.py;
    text = builtins.readFile ./update-settings.sh;
  };

  update-huds = pkgs.writeShellApplication {
    name = "update-huds";
    runtimeInputs = [
      hash-hud
      pkgs.findutils
      pkgs.git
      pkgs.jq
    ];
    text = builtins.readFile ./update-huds.sh;
  };
}
