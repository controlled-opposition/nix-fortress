{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.programs) tf2;
  cfg = tf2.mastercomfig;
  release = lib.trivial.importJSON ./release.json;

  fetch =
    name:
    pkgs.fetchurl {
      url = "https://github.com/mastercomfig/mastercomfig/releases/download/${release.version}/mastercomfig-${name}.vpk";
      hash = release.hashes.${name};
    };

  packageNames = [ "base" ] ++ map (addon: "addon-${addon}") cfg.addons;
  setModules = lib.attrsets.filterAttrs (_: level: level != null) cfg.modules;

  cfgFiles = {
    "overrides/setup_hook" = "preset=${cfg.preset}";
    "overrides/modules" = lib.strings.concatLines (
      lib.attrsets.mapAttrsToList (name: level: "${name}=${level}") setModules
    );
    "app/addons" = lib.strings.concatMapStrings (addon: "exec addons/${addon}.cfg\n") cfg.addons;
  };

  shadowedNames = lib.lists.intersectLists (builtins.attrNames tf2.cfg) [
    "autoexec"
    "demoman"
    "engineer"
    "heavyweapons"
    "listenserver"
    "medic"
    "pyro"
    "scout"
    "sniper"
    "soldier"
    "spy"
  ];
in
{
  imports = [ ./options.nix ];

  config = lib.modules.mkIf cfg.enable {
    assertions = [
      {
        assertion = shadowedNames == [ ];
        message = ''
          mastercomfig ships its own version of these `programs.tf2.cfg` files, so the game would ignore yours: ${lib.strings.concatStringsSep ", " shadowedNames}.
          Prefix their names with `overrides/`, for example `cfg."overrides/autoexec"`.
        '';
      }
    ];

    programs.tf2 = {
      custom = lib.attrsets.mapAttrs' (
        name: _: lib.attrsets.nameValuePair "mastercomfig-${name}.vpk" (fetch name)
      ) (lib.attrsets.genAttrs packageNames lib.trivial.id);
      cfg = lib.attrsets.filterAttrs (_: text: text != "") cfgFiles;
    };
  };
}
