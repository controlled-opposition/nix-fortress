{
  lib,
  pkgs,
  imagePath,
  weapons,
}:
let
  stock = lib.trivial.importJSON ./weapons.json;
  toVDF = import ./vdf.nix;
  patch = import ./patch.nix {
    inherit lib;
    textures = import ./textures.nix { inherit lib imagePath; };
  };

  patched = builtins.mapAttrs (name: { script, ... }: patch weapons.${name} script) stock;
  changed = lib.attrsets.filterAttrs (name: script: script != stock.${name}.script) patched;
in
lib.attrsets.mapAttrs' (
  name: script:
  lib.attrsets.nameValuePair "nix-fortress/scripts/${name}.txt" (
    pkgs.writeText "${name}.txt" (toVDF {
      WeaponData = script;
    })
  )
) changed
