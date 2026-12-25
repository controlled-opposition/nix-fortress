{ lib, textures }:
weapon: script:
let
  choose =
    choice: stock: replacement:
    {
      inherit stock;
    }
    .${choice} or replacement;

  texture = choice: stock: choose choice stock textures.${choice};
  effect = choice: stock: choose choice stock choice;
  shown = lib.strings.optionalString;

  explosion = weapon.explosion or "stock";
  playerExplosion = weapon.playerExplosion or "same";

  patchedTextures = {
    crosshair = texture weapon.crosshair;
    zoom = texture (weapon.scopedCrosshair or "stock");
  };

  patchedFields = {
    TextureData = builtins.mapAttrs (name: stock: (patchedTextures.${name} or lib.trivial.id) stock);
    MuzzleFlashParticleEffect = shown (weapon.muzzleFlash or true);
    BrassModel = shown (weapon.shells or true);
    TracerEffect = shown (weapon.tracers or true);
    ExplosionEffect = effect explosion;
    ExplosionWaterEffect = effect explosion;
    ExplosionPlayerEffect = effect ({ same = explosion; }.${playerExplosion} or playerExplosion);
  };
in
builtins.mapAttrs (name: stock: (patchedFields.${name} or lib.trivial.id) stock) script
