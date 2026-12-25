{ config, lib, ... }:
let
  inherit (config.programs.tf2.mastercomfig) enable binds;
  toConfig = import ./to-config.nix { inherit lib; };
  classFiles = builtins.removeAttrs (import ../class-files.nix) [ "default" ];
  classBinds = builtins.removeAttrs binds [ "default" ];

  keysOf = layers: lib.lists.unique (lib.lists.concatMap builtins.attrNames layers);
  classKeys = keysOf (builtins.attrValues classBinds);
  missingDefaults = lib.lists.subtractLists (builtins.attrNames binds.default) classKeys;
  unknownKeys = lib.lists.subtractLists (lib.trivial.importJSON ./keys.json) (
    keysOf (builtins.attrValues binds)
  );

  sharedBinds = builtins.intersectAttrs (lib.attrsets.genAttrs classKeys lib.trivial.id) binds.default;

  classCfg = lib.attrsets.mapAttrs' (
    class: file: lib.attrsets.nameValuePair "app/${file}" (toConfig binds.${class})
  ) classFiles;

  # Runs before every class config, so a class's binds do not carry over to the next class.
  sharedCfg = {
    "app/autoexec" = toConfig binds.default;
    "app/game_overrides" = toConfig sharedBinds;
  };
in
{
  imports = [ ./options.nix ];

  config = lib.modules.mkIf enable {
    assertions = [
      {
        assertion = unknownKeys == [ ];
        message = ''
          The game has no keys with these names, which `programs.tf2.mastercomfig.binds` uses: ${lib.strings.concatStringsSep ", " unknownKeys}.
          Letters are lowercase and other names are uppercase. See `modules/mastercomfig/binds/keys.json` for all of them.
        '';
      }
      {
        assertion = missingDefaults == [ ];
        message = ''
          A class binds these keys in `programs.tf2.mastercomfig.binds`, so the binds would carry over to other classes: ${lib.strings.concatStringsSep ", " missingDefaults}.
          Bind them in `binds.default` too, or set them to null there to leave them unbound.
        '';
      }
    ];

    programs.tf2.cfg = lib.attrsets.filterAttrs (_: text: text != "") (
      lib.attrsets.unionOfDisjoint classCfg sharedCfg
    );
  };
}
