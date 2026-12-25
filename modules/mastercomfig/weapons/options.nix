{ config, lib, ... }:
let
  inherit (config.programs.tf2.mastercomfig.weapons) default;
  weapons = lib.trivial.importJSON ./weapons.json;
  crosshairs = lib.trivial.importJSON ./crosshairs.json;

  crosshairType = lib.types.enum (
    [ "stock" ] ++ builtins.attrNames crosshairs.sprites ++ builtins.attrNames crosshairs.images
  );

  explosions = [
    "stock"
    "ExplosionCore_sapperdestroyed"
    "duck_collect_trail_special_red"
    "electrocuted_blue_flash"
    "electrocuted_red_flash"
    "eotl_pyro_pool_explosion_flash"
    "muzzle_minigun_starflash01"
  ];

  mkOptions = subject: defaults: {
    crosshair = lib.options.mkOption {
      type = crosshairType;
      default = defaults.crosshair;
      example = "crosshair5";
      description = "Crosshair shape for ${subject}. `stock` keeps Valve's crosshair.";
    };

    muzzleFlash = lib.options.mkOption {
      type = lib.types.bool;
      default = defaults.muzzleFlash;
      description = "Whether to show muzzle flashes for ${subject}.";
    };

    shells = lib.options.mkOption {
      type = lib.types.bool;
      default = defaults.shells;
      description = "Whether to show ejected shell casings for ${subject}.";
    };

    tracers = lib.options.mkOption {
      type = lib.types.bool;
      default = defaults.tracers;
      description = "Whether to show bullet tracers for ${subject}.";
    };

    explosion = lib.options.mkOption {
      type = lib.types.enum explosions;
      default = defaults.explosion;
      description = "Explosion effect for ${subject}. `duck_collect_trail_special_red` is invisible.";
    };

    playerExplosion = lib.options.mkOption {
      type = lib.types.enum ([ "same" ] ++ explosions);
      default = defaults.playerExplosion;
      description = "Explosion effect for ${subject} when hitting a player. `same` follows `explosion`.";
    };

    scopedCrosshair = lib.options.mkOption {
      type = crosshairType;
      default = "stock";
      example = "cpma_1";
      description = "Crosshair shape for ${subject} while scoped. `stock` uses the weapon's crosshair.";
    };
  };

  defaultOptions = builtins.removeAttrs (mkOptions "every weapon" {
    crosshair = "stock";
    muzzleFlash = true;
    shells = true;
    tracers = true;
    explosion = "stock";
    playerExplosion = "same";
  }) [ "scopedCrosshair" ];

  weaponOptions = builtins.mapAttrs (
    _:
    { names, options, ... }:
    lib.attrsets.getAttrs options (mkOptions (lib.strings.concatStringsSep ", " names) default)
  ) weapons;
in
{
  options.programs.tf2.mastercomfig.weapons = lib.attrsets.unionOfDisjoint weaponOptions {
    default = defaultOptions;
  };
}
