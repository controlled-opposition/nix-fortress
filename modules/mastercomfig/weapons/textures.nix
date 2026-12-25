{ lib, imagePath }:
let
  crosshairs = lib.trivial.importJSON ./crosshairs.json;

  images = builtins.mapAttrs (
    name:
    { size, ... }:
    {
      file = imagePath name;
      x = "0";
      y = "0";
      width = size;
      height = size;
    }
  ) crosshairs.images;

  sprites = builtins.mapAttrs (
    _:
    {
      x,
      y,
      size,
    }:
    {
      file = "sprites/crosshairs";
      inherit x y;
      width = size;
      height = size;
    }
  ) crosshairs.sprites;
in
lib.attrsets.unionOfDisjoint images sprites
