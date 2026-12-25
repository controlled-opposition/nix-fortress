{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.programs.tf2.mastercomfig) enable;
  weapons = builtins.removeAttrs config.programs.tf2.mastercomfig.weapons [ "default" ];

  # `sv_pure` servers allow custom images in this directory.
  imagePath = name: "vgui/replay/thumbnails/${lib.strings.toLower name}";

  chosen = lib.lists.remove "stock" (
    lib.lists.concatMap (weapon: [
      weapon.crosshair
      (weapon.scopedCrosshair or "stock")
    ]) (builtins.attrValues weapons)
  );

  images = import ./images.nix {
    inherit
      lib
      pkgs
      imagePath
      chosen
      ;
  };

  scripts = import ./scripts.nix {
    inherit
      lib
      pkgs
      imagePath
      weapons
      ;
  };

  cfgFiles."app/autoexec" = import ./autoexec.nix { inherit lib chosen; };
in
{
  imports = [ ./options.nix ];

  config.programs.tf2 = lib.modules.mkIf enable {
    cfg = lib.attrsets.filterAttrs (_: text: text != "") cfgFiles;
    custom = lib.modules.mkMerge [
      scripts
      images.textures
      images.materials
    ];
  };
}
