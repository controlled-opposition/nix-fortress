{ config, lib, ... }:
let
  inherit (config.programs.tf2.mastercomfig) enable crosshair;
  files = import ../class-files.nix;

  withoutNulls = lib.attrsets.filterAttrs (_: value: value != null);

  # Color mode 5 is the only one that reads the red, green and blue values.
  colorMode = lib.trivial.mapNullable (_: 5);
  toLine = name: value: "${name} ${toString value}";

  toCvars =
    {
      color,
      alpha,
      scale,
    }:
    withoutNulls {
      cl_crosshaircolor = colorMode color;
      cl_crosshair_red = color.red or null;
      cl_crosshair_green = color.green or null;
      cl_crosshair_blue = color.blue or null;
      cl_crosshairalpha = alpha;
      cl_crosshair_scale = scale;
    };

  toConfig =
    settings: lib.strings.concatLines (lib.attrsets.mapAttrsToList toLine (toCvars settings));

  cfgFiles = lib.attrsets.mapAttrs' (
    class: settings: lib.attrsets.nameValuePair "app/${files.${class}}" (toConfig settings)
  ) crosshair;

  usedSettings = lib.lists.unique (
    lib.lists.concatMap (settings: builtins.attrNames (withoutNulls settings)) (
      builtins.attrValues crosshair
    )
  );
  missingDefaults = lib.lists.subtractLists (builtins.attrNames (withoutNulls crosshair.default)) usedSettings;
in
{
  imports = [ ./options.nix ];

  config = lib.modules.mkIf enable {
    assertions = [
      {
        assertion = missingDefaults == [ ];
        message = ''
          A class sets these `programs.tf2.mastercomfig.crosshair` options, so they would carry over to other classes: ${lib.strings.concatStringsSep ", " missingDefaults}.
          Set them in `crosshair.default` too.
        '';
      }
    ];

    programs.tf2.cfg = lib.attrsets.filterAttrs (_: text: text != "") cfgFiles;
  };
}
