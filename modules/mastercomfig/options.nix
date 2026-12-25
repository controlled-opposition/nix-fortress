{ lib, ... }:
let
  release = lib.trivial.importJSON ./release.json;
  levels = lib.trivial.importJSON ./levels.json;

  addonNames = map (lib.strings.removePrefix "addon-") (
    builtins.attrNames (builtins.removeAttrs release.hashes [ "base" ])
  );

  moduleOption =
    name: values:
    lib.options.mkOption {
      type = lib.types.nullOr (lib.types.enum (lib.lists.unique (values ++ [ "custom" ])));
      default = null;
      description = "Level of the `${name}` module. `custom` leaves its settings to you, and null follows the preset.";
    };
in
{
  options.programs.tf2.mastercomfig = {
    enable = lib.options.mkEnableOption "mastercomfig ${release.version}";

    preset = lib.options.mkOption {
      type = lib.types.enum levels.preset;
      example = "high";
      description = "Quality preset. It has no default, so it must be chosen explicitly.";
    };

    addons = lib.options.mkOption {
      type = lib.types.listOf (lib.types.enum addonNames);
      default = [ ];
      example = [
        "flat-mouse"
        "no-tutorial"
      ];
      description = "Addons to install and run.";
    };

    modules = lib.options.mkOption {
      type = lib.types.submodule {
        options = builtins.mapAttrs moduleOption (builtins.removeAttrs levels [ "preset" ]);
      };
      default = { };
      example = {
        gibs = "off";
        fpscap = "1000";
      };
      description = ''
        Module levels that differ from the preset. Setting any of them replaces
        a hand-written `tf/cfg/overrides/modules.cfg`.
      '';
    };
  };
}
