{ lib, ... }:
let
  mkChannel =
    channel:
    lib.options.mkOption {
      type = lib.types.ints.u8;
      description = "Amount of ${channel}.";
    };

  colorType = lib.types.submodule {
    options = lib.attrsets.genAttrs [
      "red"
      "green"
      "blue"
    ] mkChannel;
  };

  classOptions = {
    color = lib.options.mkOption {
      type = lib.types.nullOr colorType;
      default = null;
      example = {
        red = 0;
        green = 255;
        blue = 0;
      };
      description = "Crosshair color. Leave it null to keep the color set in the game.";
    };

    alpha = lib.options.mkOption {
      type = lib.types.nullOr lib.types.ints.u8;
      default = null;
      example = 255;
      description = "Crosshair opacity. Leave it null to keep the opacity set in the game.";
    };

    scale = lib.options.mkOption {
      type = lib.types.nullOr (lib.types.ints.between 16 64);
      default = null;
      example = 32;
      description = "Crosshair scale. Leave it null to keep the scale set in the game.";
    };
  };
in
{
  options.programs.tf2.mastercomfig.crosshair = builtins.mapAttrs (_: _: classOptions) (
    import ../class-files.nix
  );
}
