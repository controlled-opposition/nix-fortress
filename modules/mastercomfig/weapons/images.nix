{
  lib,
  pkgs,
  imagePath,
  chosen,
}:
let
  crosshairs = lib.trivial.importJSON ./crosshairs.json;
  toVDF = import ./vdf.nix;
  images = lib.attrsets.filterAttrs (name: _: builtins.elem name chosen) crosshairs.images;
in
{
  textures = lib.attrsets.mapAttrs' (
    name:
    { hash, ... }:
    lib.attrsets.nameValuePair "nix-fortress/materials/${imagePath name}.vtf" (
      pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/mastercomfig/comfig-app/${crosshairs.revision}/public/assets/app/crosshairs/${name}.vtf";
        inherit hash;
      }
    )
  ) images;

  materials = lib.attrsets.mapAttrs' (
    name: _:
    lib.attrsets.nameValuePair "nix-fortress/materials/${imagePath name}.vmt" (
      pkgs.writeText "${name}.vmt" (toVDF {
        UnlitGeneric = {
          "$basetexture" = imagePath name;
          "$ignorez" = "1";
          "$no_fullbright" = "1";
          "$translucent" = "1";
          "$vertexcolor" = "1";
        };
      })
    )
  ) images;
}
