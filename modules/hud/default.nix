{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.tf2.hud;
  huds = lib.trivial.importJSON ./huds.json;

  # Some HUDs only work in a folder with a certain name.
  folder = huds.${cfg.name}.folder or cfg.name;

  # Links both under plain names, because `symlinkJoin` splits paths at spaces.
  layers = pkgs.linkFarm "tf2-hud-layers" {
    files = pkgs.linkFarm "tf2-hud-files" cfg.files;
    hud = cfg.source;
  };
in
{
  imports = [ ./options.nix ];

  config = lib.modules.mkIf (cfg.name != null) {
    assertions = [
      {
        assertion = cfg.source != null;
        message = ''
          `programs.tf2.hud.name` is "${cfg.name}", which is not in nix-fortress's `modules/hud/huds.json`.
          Check the spelling, or set `programs.tf2.hud.source` to the HUD's files.
        '';
      }
    ];

    # The first path that has a file wins.
    programs.tf2.custom.${folder} = pkgs.symlinkJoin {
      name = "tf2-hud";
      paths = [
        "${layers}/files"
        "${layers}/hud"
      ];
    };
  };
}
